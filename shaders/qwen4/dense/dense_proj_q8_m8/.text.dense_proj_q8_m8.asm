L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r3.1<0;1,0>:d     3:w               {A@1}
(W)     add (1|M0)               r2.4<1>:d     r3.8<0;1,0>:ub    r2.3<0;1,0>:d    {I@1}
(W)     and (1|M0)               r2.3<1>:d     r2.0<0;1,0>:d     31:w               {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w               {Compacted,I@1}
(W&f0.0) cmp (16|M0)  (lt)f0.0   null<1>:d     r2.4<0;1,0>:ud    r2.1<0;1,0>:ud  
(~f0.0) goto (16|M0)                         L11632                  L11632                
L192:
(W)     mov (8|M0)               r96.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r2.3<1>:d     r2.4<0;1,0>:d     2:w              
(W)     add (8|M0)               r96.8<1>:w    r96.0<1;1,0>:w    8:w               {I@2}
(W)     shr (1|M0)               r98.7<1>:ud   r2.0<0;1,0>:ud    4:w              
(W)     addc (1|M0)              r99.0<1>:ud   r2.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
        mov (16|M0)              r78.0<1>:d    r96.0<1;1,0>:uw                  {I@3}
(W)     shr (1|M0)               r2.5<1>:ud    r2.4<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r98.7<0;1,0>:ud   r78.0<1;1,0>:ud  {I@3}
(W)     add3 (1|M0)              r98.6<1>:ud   r4.0<0;0>:ud      r2.5<0;0>:ud      r1.7<0>:ud       {I@2}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.2<0;1,0>:d     0:w              
(W)     mov (1|M0)               r102.0<2>:f   r99.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r102.1<2>:d   r98.6<0;1,0>:d                   {I@2}
(f0.0)  goto (16|M0)                         L512                  L512                
L400:
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L512                  L8200                
L512:
        join (16|M0)                         L8200                                
L528:
(W)     add (1|M0)               r2.3<1>:d     r2.1<0;1,0>:d     -1:w              
(W)     shr (1|M0)               r99.4<1>:ud   r2.0<0;1,0>:ud    2:w              
(W)     sel (1|M0)    (lt)f0.0   r2.3<1>:ud    r2.4<0;1,0>:ud    r2.3<0;1,0>:ud   {I@2}
// Eight rows share a tile: 128-byte weight pieces (8 panels) and 16-byte scale pieces take turns by row.
(W)     and (1|M0)               r101.0<1>:ud  r2.3<0;1,0>:ud    7:w               {I@1}
(W)     and (1|M0)               r101.1<1>:ud  r2.3<0;1,0>:ud    -8:w
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x1:uw             
(W)     mul (1|M0)               acc0.0<1>:d   r101.1<0;1,0>:d   r98.14<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r100.0<1>:d   r101.1<0;1,0>:d   r98.7<0;1,0>:d
(W)     mul (1|M0)               acc0.0<1>:ud  r99.4<0;1,0>:ud   0x30:uw             
(W)     mach (1|M0)              r5.0<1>:ud    r99.4<0;1,0>:ud   0x30:ud              {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.2<0;1,0>:ud    0x2:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r99.4<0;1,0>:ud   0x50:uw             
(W)     mov (1|M0)               r97.2<1>:d    r5.0<0;1,0>:d                    {I@4}
(W)     mach (1|M0)              r5.0<1>:ud    r99.4<0;1,0>:ud   0x50:ud              {AccWrEn}
(W)     mov (1|M0)               r97.3<1>:ud   r4.0<0;1,0>:ud                   {I@4}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r99.4<0;1,0>:ud   0x60:uw             
(W)     mov (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d                    {I@4}
(W)     mach (1|M0)              r5.0<1>:ud    r99.4<0;1,0>:ud   0x60:ud              {AccWrEn}
(W)     mov (1|M0)               r99.2<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r99.3<1>:uw   f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               r2.7<1>:ud    r4.0<0;1,0>:ud                   {I@6}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x4:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.2<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r99.4<0;1,0>:ud   0x70:uw             
(W)     cmp (16|M0)   (gt)f1.1   null<1>:d     r2.2<0;1,0>:ud    0x3:uw             
(W)     mov (1|M0)               r2.4<1>:d     r5.0<0;1,0>:d                    {I@7}
(W)     mach (1|M0)              r5.0<1>:ud    r99.4<0;1,0>:ud   0x70:ud              {AccWrEn}
(W)     mov (1|M0)               r2.5<1>:ud    r4.0<0;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r92.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r88.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r84.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r80.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r99.5<1>:uw   f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               r99.6<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x6:uw             
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.2<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r98.5<1>:d    r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r98.4<1>:d    r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r98.3<1>:d    r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r98.2<1>:d    r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r98.1<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r98.0<1>:d    r1.1<0;1,0>:d                   
(W)     shl (1|M0)               r97.7<1>:d    r99.4<0;1,0>:d    4:w              
(W)     shr (1|M0)               r97.6<1>:ud   r99.4<0;1,0>:ud   28:w              
(W)     shl (1|M0)               r97.5<1>:d    r99.4<0;1,0>:d    5:w              
(W)     shr (1|M0)               r97.4<1>:ud   r99.4<0;1,0>:ud   27:w              
(W)     shl (1|M0)               r97.1<1>:d    r99.4<0;1,0>:d    6:w              
(W)     shr (1|M0)               r97.0<1>:ud   r99.4<0;1,0>:ud   26:w              
(W)     mov (1|M0)               r99.4<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r2.3<1>:ud    r4.0<0;1,0>:ud                  
// r104 = panel offset of lane q: q % 8 + q / 8 * 64. r106 = byte offset of its scale dword: q & 12.
        sync.nop                             null                             {A@1}
(W)     shl (1|M0)               r101.3<1>:ud  r101.0<0;1,0>:ud  4:w
(W)     shl (1|M0)               r101.4<1>:ud  r101.0<0;1,0>:ud  3:w
(W)     add (1|M0)               r101.2<1>:d   r100.0<0;1,0>:d   r101.3<0;1,0>:d  {I@2}
(W)     add (1|M0)               r100.0<1>:d   r100.0<0;1,0>:d   r101.4<0;1,0>:d  {I@2}
        shr (16|M0)              r104.0<1>:ud  r78.0<1;1,0>:ud   3:w
        and (16|M0)              r106.0<1>:d   r78.0<1;1,0>:d    12:w
        mul (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   56:w               {I@2}
        add (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   r78.0<1;1,0>:d   {I@1}
        sync.nop                             null                             {I@1}
L1328:
        add (16|M0)              r4.0<1>:d     r100.0<0;1,0>:d   r104.0<1;1,0>:d  {F@1}
        shl (16|M0)              r8.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r6.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        addc (8|M0)              r18.0<1>:ud   r8.0<1;1,0>:ud    r98.5<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r16.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r98.4<0>:ud      {I@2}
        addc (8|M8)              r19.0<1>:ud   r9.0<1;1,0>:ud    r98.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r17.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r98.4<0>:ud     
        add (16|M0)              r6.0<1>:d     r101.2<0;1,0>:d   r106.0<1;1,0>:d
        addc (8|M0)              r60.0<1>:ud   r98.3<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        add (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud  r98.2<0;1,0>:ud 
        addc (8|M8)              r61.0<1>:ud   r98.3<0;1,0>:ud   r7.0<1;1,0>:ud   {AccWrEn}
        add (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud  r98.2<0;1,0>:ud 
(f1.0)  goto (16|M0)                         L8144                  L8144                
L1496:
        shl (16|M0)              r8.0<1>:d     r78.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r6.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    r98.1<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        mov (8|M0)               r54.0<2>:d    r60.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r98.0<0>:ud      {I@3}
        addc (8|M8)              r13.0<1>:ud   r7.0<1;1,0>:ud    r98.1<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r6.0<2>:d     r18.0<1;1,0>:d                  
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r9.0<1;0>:ud      r98.0<0>:ud     
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@6}
        mov (8|M0)               r6.1<2>:d     r16.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r19.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M8)               r8.1<2>:d     r17.0<1;1,0>:d                  
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@7}
        send.ugm (16|M0)         r22      r6      null:0  0x0            0x08803580           {A@2,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,$1.src}
        add (8|M8)               r8.1<2>:ud    r17.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r46      r6      null:0  0x0            0x08803580           {A@2,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r6.0<2>:d     r12.0<1;1,0>:d                   {$2.src}
        mov (8|M8)               r8.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r6.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r8.1<2>:d     r11.0<1;1,0>:d                  
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r6      null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r17.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r6      null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r6.1<2>:ud    r16.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r14.0<1;1,0>:d                  
        add (8|M8)               r8.1<2>:ud    r17.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r8.0<2>:d     r15.0<1;1,0>:d                  
        mov (8|M8)               r56.0<2>:d    r61.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r6      null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r54.1<2>:d    r58.0<1;1,0>:d                  
        mov (8|M8)               r56.1<2>:d    r59.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.1   null<1>:d     r4.0<1;1,0>:d     2:w              
        send.ugm (16|M0)         r6       r54     null:0  0x0            0x08200580           {A@2,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.src}
        mov (16|M0)              r8.0<4>:ub    r24.3<4;1,0>:ub                  {$1.dst}
        mov (16|M0)              r76.0<1>:f    r8.0<4;1,0>:b                    {I@1}
        mov (16|M0)              r8.0<4>:ub    r24.2<4;1,0>:ub                  {F@1}
        mov (16|M0)              r74.0<1>:f    r8.0<4;1,0>:b                    {I@1}
        mul (16|M0)              acc0.0<1>:f   r52.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$2.dst}
        mov (16|M0)              r52.0<4>:ub   r24.1<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r74.0<1>:f      
        mov (16|M0)              r72.0<1>:f    r52.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r70.0<1>:f    r24.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r72.0<1>:f       {F@2}
        mov (16|M0)              r48.0<4>:ub   r22.3<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r70.0<1>:f      
        mov (16|M0)              r68.0<1>:f    r48.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r48.0<4>:ub   r22.2<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$3.dst}
        mov (16|M0)              r66.0<1>:f    r48.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r44.0<4>:ub   r22.1<4;1,0>:ub                  {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f       {F@1}
        mov (16|M0)              r60.0<1>:f    r44.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r58.0<1>:f    r22.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f       {F@2}
        mov (16|M0)              r40.0<4>:ub   r26.3<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        sync.nop                             null                             {Compacted,$6.src}
        mov (16|M0)              r56.0<1>:f    r40.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r40.0<4>:ub   r26.2<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r56.0<1>:f       {$4.dst}
        mov (16|M0)              r54.0<1>:f    r40.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r36.0<4>:ub   r26.1<4;1,0>:ub                  {F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r54.0<1>:f       {F@1}
        mov (16|M0)              r52.0<1>:f    r36.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r50.0<1>:f    r26.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r52.0<1>:f       {F@2}
        mov (16|M0)              r32.0<4>:ub   r28.3<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r50.0<1>:f      
        mov (16|M0)              r48.0<1>:f    r32.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r32.0<4>:ub   r28.2<4;1,0>:ub                  {F@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$5.dst}
        mov (16|M0)              r46.0<1>:f    r32.0<4;1,0>:b                   {I@1}
        mov (16|M0)              r20.0<4>:ub   r28.1<4;1,0>:ub                  {F@2}
        mov (16|M0)              r5.0<1>:uw    r6.0<2;1,0>:uw                   {$6.dst}
        mov (16|M0)              r4.0<1>:uw    r6.1<2;1,0>:uw                  
        mov (16|M0)              r8.0<1>:f     r20.0<4;1,0>:b                   {I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f       {F@2}
(f1.1)  sel (16|M0)              r18.0<1>:hf   r5.0<1;1,0>:hf    r4.0<1;1,0>:hf   {A@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f        {F@3}
(W)     mov (1|M0)               f1.1<1>:uw    r99.2<0;1,0>:uw                  {F@2}
        mov (16|M0)              r6.0<1>:f     r28.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f        {F@1}
        mov (8|M0)               r4.0<1>:f     r18.0<1;1,0>:hf                 
        mov (8|M8)               r5.0<1>:f     r18.8<1;1,0>:hf                 
        mad (16|M0)              r80.0<1>:f    r80.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted,F@1}
(~f1.1) goto (16|M0)                         L8144                  L8144                
L3000:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r97.7<0;1,0>:ud  {AccWrEn,Compacted,F@1}
(W)     mov (1|M0)               f1.1<1>:uw    r99.3<0;1,0>:uw                 
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r97.6<0>:ud     
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r97.7<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r97.6<0>:ud     
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@5}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$7.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$9.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f1.1) goto (16|M0)                         L8144                  L8144                
L3744:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r97.5<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r99.4<0;1,0>:uw                 
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r97.4<0>:ud     
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r97.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r97.4<0>:ud     
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@5}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$11.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f1.1) goto (16|M0)                         L8144                  L8144                
L4488:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r97.3<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r99.5<0;1,0>:uw                 
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r97.2<0>:ud     
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r97.3<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r97.2<0>:ud     
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@5}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$15.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f1.1) goto (16|M0)                         L8144                  L8144                
L5232:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r97.1<0;1,0>:ud  {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r99.6<0;1,0>:uw                 
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r97.0<0>:ud     
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r97.1<0;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r97.0<0>:ud     
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@5}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$3.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$5.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f1.1) goto (16|M0)                         L8144                  L8144                
L5976:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r2.6<0>:ud      
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$7.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$9.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$10} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f0.1) goto (16|M0)                         L8144                  L8144                
L6704:
        addc (8|M0)              r20.0<1>:ud   r12.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M8)              r21.0<1>:ud   r13.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r2.4<0>:ud      
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r22.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r30      r14     null:0  0x0            0x08803580           {A@2,$11} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r14.0<2>:d    r20.0<1;1,0>:d                   {$11.src}
        mov (8|M8)               r16.0<2>:d    r21.0<1;1,0>:d                  
        mov (8|M0)               r14.1<2>:d    r18.0<1;1,0>:d                  
        mov (8|M8)               r16.1<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r38      r14     null:0  0x0            0x08803580           {A@2,$12} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r23.0<1>:ud   r21.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r14.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r14.0<2>:d    r22.0<1;1,0>:d                  
        add (8|M8)               r16.1<2>:ud   r25.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r16.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         r22      r14     null:0  0x0            0x08803580           {A@1,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r14.0<1>:ud   r20.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$13.src}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r21.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r16.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r62.0<2>:d    r14.0<1;1,0>:d                  
        add (8|M8)               r64.1<2>:ud   r17.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r64.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (16|M0)         r14      r62     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r36.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r68.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r56.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r48.0<1>:f       {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
(~f0.0) goto (16|M0)                         L8144                  L8144                
L7432:
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,Compacted,A@1}
        add3 (8|M0)              r14.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r15.0<1>:ud   acc0.0<1;0>:ud    r11.0<1;0>:ud     r2.0<0>:ud      
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   0x10:ud              {AccWrEn,I@4}
        add (8|M0)               r10.1<2>:ud   r20.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M8)               r12.1<2>:ud   r21.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r12.0<2>:d    r19.0<1;1,0>:d                  
        addc (8|M0)              r18.0<1>:ud   r16.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r26      r10     null:0  0x0            0x08803580           {A@2,$15} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r10.0<2>:d    r16.0<1;1,0>:d                   {$15.src}
        mov (8|M8)               r12.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r10.1<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r12.1<2>:d    r15.0<1;1,0>:d                  
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r34      r10     null:0  0x0            0x08803580           {A@2,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M8)              r19.0<1>:ud   r17.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,$0.src}
        add (8|M0)               r10.1<2>:ud   r20.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r10.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M8)               r12.1<2>:ud   r21.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r12.0<2>:d    r19.0<1;1,0>:d                  
        send.ugm (16|M0)         r18      r10     null:0  0x0            0x08803580           {A@1,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        addc (8|M0)              r10.0<1>:ud   r16.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r17.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r42.1<2>:ud   r12.0<1;1,0>:ud   r14.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r42.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M8)               r44.1<2>:ud   r13.0<1;1,0>:ud   r15.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r44.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (16|M0)         r10      r42     null:0  0x0            0x08803580           {A@1,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mul (16|M0)              acc0.0<1>:f   r32.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r74.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r72.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r26.0<1;0>:f      r70.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r68.0<1>:f       {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r66.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r60.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r58.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r56.0<1>:f       {$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r54.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r52.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r50.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r48.0<1>:f       {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r46.0<1>:f      
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r8.0<1>:f       
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r6.0<1>:f       
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r4.0<1>:f        {Compacted}
L8144:
        join (16|M0)                         L8200                                
L8160:
        add (16|M0)              r78.0<1>:d    r78.0<1;1,0>:d    16:w               {Compacted}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r78.0<1;1,0>:ud   r98.7<0;1,0>:ud  {I@1}
// Sixteen panels on: two weight pieces of 64 panels, one scale piece of 128 bytes.
        add (16|M0)              r104.0<1>:d   r104.0<1;1,0>:d   128:w
        add (16|M0)              r106.0<1>:d   r106.0<1;1,0>:d   128:w
        sync.nop                             null                             {I@1}
(f1.1)  goto.b (16|M0)                       L8200                  L1328                
L8200:
        join (16|M0)                         L11632                                
L8216:
(f1.0)  goto (16|M0)                         L11632                  L11632                
L8232:
        cmp (16|M0)   (eq)f1.1   null<1>:w     r96.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r98.0<1>:f    r80.0<1;1,0>:f                  
(W)     mov (4|M0)               r2.4<1>:ud    r80.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r81.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r81.4<1;1,0>:ud                  {F@3}
(~f1.1) goto (16|M0)                         L8552                  L8552                
L8328:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r102    r2:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8552:
        join (16|M0)                         L11632                                
L8568:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.2<0;1,0>:d     1:w              
(f1.0)  goto (16|M0)                         L11632                  L11632                
L8600:
(W)     mov (4|M0)               r98.0<1>:f    r82.0<1;1,0>:f                  
(W)     mov (4|M0)               r2.4<1>:ud    r82.4<1;1,0>:ud                  {$3.src}
(W)     mov (4|M0)               r4.0<1>:f     r83.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r83.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L8984                  L8984                
L8680:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    30:w               {F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r98.0<2>:d    r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r2.3<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r98     r6:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8984:
        join (16|M0)                         L11632                                
L9000:
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.2<0;1,0>:ud    0x2:uw             
(~f0.1) goto (16|M0)                         L11632                  L11632                
L9032:
(W)     mov (4|M0)               r98.0<1>:f    r84.0<1;1,0>:f                   {$4.src}
(W)     mov (4|M0)               r2.4<1>:ud    r84.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r85.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r85.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L9416                  L9416                
L9112:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    29:w               {F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r98.0<2>:d    r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r2.3<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r98     r6:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9416:
        join (16|M0)                         L11632                                
L9432:
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r2.2<0;1,0>:d     3:w               {Compacted}
(f0.0)  goto (16|M0)                         L11632                  L11632                
L9456:
(W)     mov (4|M0)               r98.0<1>:f    r86.0<1;1,0>:f                   {$5.src}
(W)     mov (4|M0)               r2.4<1>:ud    r86.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r87.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r87.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L9856                  L9856                
L9536:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0xC:uw             
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mach (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    0xC:ud              {AccWrEn}
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@4}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r6.0<1>:ud    r99.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r98.0<2>:d    r6.0<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r98     r8:1    0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9856:
        join (16|M0)                         L11632                                
L9872:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r2.2<0;1,0>:ud    0x4:uw             
(~f1.0) goto (16|M0)                         L11632                  L11632                
L9904:
(W)     mov (4|M0)               r98.0<1>:f    r88.0<1;1,0>:f                   {$6.src}
(W)     mov (4|M0)               r2.4<1>:ud    r88.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r89.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r89.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L10288                  L10288                
L9984:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@2}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shr (1|M0)               r2.3<1>:ud    r2.1<0;1,0>:ud    28:w               {F@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted}
(W)     add (1|M0)               r6.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r2.0<1>:d     r2.1<0;1,0>:d     4:w               {Compacted,F@1}
(W)     addc (1|M0)              r4.0<1>:ud    r99.0<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r98.0<2>:d    r4.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r2.3<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r98     r6:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10288:
        join (16|M0)                         L11632                                
L10304:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r2.2<0;1,0>:d     5:w              
(f0.1)  goto (16|M0)                         L11632                  L11632                
L10336:
(W)     mov (4|M0)               r98.0<1>:f    r90.0<1;1,0>:f                   {$7.src}
(W)     mov (4|M0)               r2.4<1>:ud    r90.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r91.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r91.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L10736                  L10736                
L10416:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0x14:uw             
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mach (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    0x14:ud              {AccWrEn}
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@4}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r6.0<1>:ud    r99.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r98.0<2>:d    r6.0<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r98     r8:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10736:
        join (16|M0)                         L11632                                
L10752:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r2.2<0;1,0>:ud    0x6:uw             
(~f0.0) goto (16|M0)                         L11632                  L11632                
L10784:
(W)     mov (4|M0)               r98.0<1>:f    r92.0<1;1,0>:f                   {$8.src}
(W)     mov (4|M0)               r2.4<1>:ud    r92.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r93.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r93.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L11184                  L11184                
L10864:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     add (1|M0)               r2.3<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0x18:uw             
(W)     add (1|M0)               r2.5<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mach (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    0x18:ud              {AccWrEn}
(W)     add (1|M0)               r2.4<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.3<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@4}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r6.0<1>:ud    r99.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r98.0<2>:d    r6.0<0;1,0>:d                    {I@1}
(W)     add (1|M0)               r8.0<1>:f     r2.5<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     add3 (1|M0)              r98.1<2>:ud   r2.0<0;0>:ud      r98.6<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r98     r8:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11184:
        join (16|M0)                         L11632                                
L11200:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r2.2<0;1,0>:d     7:w              
(f1.0)  goto (16|M0)                         L11632                  L11632                
L11232:
(W)     mov (4|M0)               r98.0<1>:f    r94.0<1;1,0>:f                   {$9.src}
(W)     mov (4|M0)               r2.4<1>:ud    r94.4<1;1,0>:ud                 
(W)     mov (4|M0)               r4.0<1>:f     r95.0<1;1,0>:f                  
(W)     mov (4|M0)               r4.4<1>:ud    r95.4<1;1,0>:ud                 
(~f1.1) goto (16|M0)                         L11632                  L11632                
L11312:
(W)     add (1|M0)               r98.4<1>:f    r98.0<0;1,0>:f    r98.1<0;1,0>:f   {F@2}
(W)     add (1|M0)               r2.0<1>:f     r98.2<0;1,0>:f    r98.3<0;1,0>:f  
(W)     add (1|M0)               r98.0<1>:f    r2.4<0;1,0>:f     r2.5<0;1,0>:f    {I@3}
(W)     add (1|M0)               r98.1<1>:f    r98.4<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r2.6<0;1,0>:f     r2.7<0;1,0>:f   
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    0x1C:uw             
(W)     add (1|M0)               r2.0<1>:f     r98.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r2.2<1>:f     r4.0<0;1,0>:f     r4.1<0;1,0>:f   
(W)     mach (1|M0)              r5.0<1>:ud    r2.1<0;1,0>:ud    0x1C:ud              {AccWrEn}
(W)     add (1|M0)               r2.4<1>:f     r98.1<0;1,0>:f    r2.0<0;1,0>:f    {F@2}
(W)     add (1|M0)               r2.0<1>:f     r4.2<0;1,0>:f     r4.3<0;1,0>:f   
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@3}
(W)     add (1|M0)               r2.3<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {I@5}
(W)     add (1|M0)               r2.0<1>:f     r4.6<0;1,0>:f     r4.7<0;1,0>:f   
(W)     addc (1|M0)              r6.0<1>:ud    r99.0<0;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     add (1|M0)               r2.0<1>:f     r2.2<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r98.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     add3 (1|M0)              r2.1<2>:ud    r98.0<0;0>:ud     r98.6<0;0>:ud     r5.0<0>:ud       {I@1}
(W)     add (1|M0)               r8.0<1>:f     r2.4<0;1,0>:f     r2.0<0;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               r2.0<2>:d     r6.0<0;1,0>:d                    {F@1}
(W)     send.ugm (1|M0)          null     r2      r8:1    0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11632:
        join (16|M0)                         L11648                                
L11648:
(W)     mov (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L11672:
(W)     mov (16|M0)              null<1>:ud    0x45D370ED:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4BD421BB:ud                             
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
