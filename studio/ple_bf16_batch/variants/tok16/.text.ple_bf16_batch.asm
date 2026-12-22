// tok16 as ocloc compiled it from the shipped .cl with T = 16 tokens per subgroup (each weight row read once per 16 tokens), not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r98.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r29.1<1>:d    r98.6<0;1,0>:d    4:w               {A@1}
(W)     shl (1|M0)               r2.1<1>:d     r98.1<0;1,0>:d    4:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r2.2<1>:d     r98.8<0;1,0>:ub   1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r29.1<0;1,0>:ud   r1.6<0;1,0>:ud   {I@3}
(W)     add (1|M0)               r104.2<1>:d   r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r104.2<0;1,0>:ud  r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L16608                  L16608                
L200:
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     or (1|M0)                r29.0<1>:d    r104.2<0;1,0>:d   1:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.2<1>:ud    r104.2<0;1,0>:ud  r2.1<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r29.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.2<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.2<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r100.6<1>:d   r1.6<0;1,0>:d     -r29.1<0;1,0>:d 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r15.0<1>:ud   r5.0<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r100.6<0;1,0>:ud  0x10:uw             
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     1:w               {Compacted,I@2}
(W)     shr (1|M0)               r11.1<1>:ud   r9.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r5.0<1>:ud    r11.0<0;1,0>:ud   r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add3 (1|M0)              r104.1<1>:ud  r7.0<0;0>:ud      r6.0<0;0>:ud      r1.3<0>:ud      
(W)     or (1|M0)                r4.0<1>:d     r3.0<0;1,0>:d     r11.1<0;1,0>:d   {Compacted,I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r2.1<0;1,0>:d     -1:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r1.14<0;1,0>:uw 
(W)     add3 (1|M0)              r104.0<1>:ud  r6.0<0;0>:ud      r4.0<0;0>:ud      r1.3<0>:ud       {I@3}
(W)     mach (1|M0)              r13.0<1>:ud   r29.1<0;1,0>:ud   r1.7<0;1,0>:ud   {AccWrEn}
(W)     cmp (1|M0)    (ne)f0.1   r6.0<1>:d     r7.0<0;1,0>:d     0:w               {I@4}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shl (1|M0)               r7.1<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r2.1<1>:d     -r6.0<0;1,0>:d                  
(W)     addc (1|M0)              r16.0<1>:ud   r7.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r8.0<1>:d     r2.1<0;1,0>:d     r29.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shr (1|M0)               r3.0<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r16.1<1>:ud   r5.0<0;1,0>:ud                  
(W)     or (1|M0)                r5.0<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r103.7<1>:ud  r4.0<0;0>:ud      r5.0<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r11.0<1>:d    r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r7.0<0;1,0>:ud    0x2:uw             
(W)     addc (1|M0)              r18.0<1>:ud   r11.0<0;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r2.1<1>:d     r29.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r11.1<1>:ud   r9.0<0;1,0>:ud    30:w              
(W)     mach (1|M0)              r13.0<1>:ud   r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r7.1<1>:d     r3.0<0;1,0>:d     r11.1<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r103.6<1>:ud  r4.0<0;0>:ud      r7.1<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r6.0<1>:d     r12.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r7.0<0;1,0>:ud    0x3:uw             
(W)     addc (1|M0)              r17.0<1>:ud   r6.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r29.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r6.2<1>:d     r13.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     mach (1|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r3.0<1>:d     r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r101.7<1>:ud  r8.0<0;0>:ud      r3.0<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r7.0<0;1,0>:ud    0x4:uw             
(W)     addc (1|M0)              r27.0<1>:ud   r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r4.0<1>:d     r29.1<0;1,0>:d    r3.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r7.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r3.0<1>:d     r29.1<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r5.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.2<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r26.0<1>:ud   r5.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r2.3<1>:d     r10.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r14.0<1>:ud   r3.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r7.1<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r100.5<1>:ud  r6.0<0;0>:ud      r7.1<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r4.0<1>:d     r13.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r7.0<0;1,0>:ud    0x6:uw             
(W)     shl (1|M0)               r5.2<1>:d     r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r5.1<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r25.0<1>:ud   r4.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     or (1|M0)                r2.1<1>:d     r29.1<0;1,0>:d    r7.1<0;1,0>:d    {I@4}
(W)     or (1|M0)                r8.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@3}
(W)     shl (1|M0)               r4.2<1>:d     r14.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r4.1<1>:ud    r13.0<0;1,0>:ud   30:w              
(W)     add3 (1|M0)              r100.4<1>:ud  r9.0<0;0>:ud      r8.0<0;0>:ud      r1.1<0>:ud       {I@5}
(W)     mach (1|M0)              r9.0<1>:ud    r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r6.0<1>:d     r4.2<0;1,0>:d     r4.1<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r100.3<1>:ud  r5.0<0;0>:ud      r6.0<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r7.0<0;1,0>:ud    0x7:uw             
(W)     addc (1|M0)              r24.0<1>:ud   r3.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r29.1<0;1,0>:d    r5.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r3.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     mach (1|M0)              r12.0<1>:ud   r6.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r10.0<1>:d    r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r100.2<1>:ud  r4.0<0;0>:ud      r10.0<0;0>:ud     r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r2.1<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r7.0<0;1,0>:ud    0x8:uw             
(W)     addc (1|M0)              r23.0<1>:ud   r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r29.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r9.0<1>:ud    r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r7.0<0;1,0>:ud    0x9:uw             
(W)     or (1|M0)                r7.1<1>:d     r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r6.0<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r100.1<1>:ud  r3.0<0;0>:ud      r7.1<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     addc (1|M0)              r22.0<1>:ud   r6.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r3.0<1>:d     r29.1<0;1,0>:d    r2.1<0;1,0>:d   
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.2<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r9.0<1>:ud    r7.0<0;1,0>:ud    0xA:uw             
(W)     shl (1|M0)               r7.1<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.1<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     or (1|M0)                r2.1<1>:d     r29.1<0;1,0>:d    r9.0<0;1,0>:d    {Compacted,I@3}
(W)     addc (1|M0)              r21.0<1>:ud   r7.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     or (1|M0)                r10.0<1>:d    r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@4}
(W)     shl (1|M0)               r7.3<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r7.2<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     add3 (1|M0)              r100.0<1>:ud  r11.0<0;0>:ud     r10.0<0;0>:ud     r1.1<0>:ud       {I@5}
(W)     mach (1|M0)              r11.0<1>:ud   r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r8.0<1>:d     r7.3<0;1,0>:d     r7.2<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r29.7<1>:ud   r6.0<0;0>:ud      r8.0<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r10.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r7.0<0;1,0>:ud    0xB:uw             
(W)     addc (1|M0)              r20.0<1>:ud   r3.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r7.1<1>:d     r29.1<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r3.2<1>:d     r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.1<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     mach (1|M0)              r9.0<1>:ud    r7.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r4.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r29.6<1>:ud   r5.0<0;0>:ud      r4.0<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r2.1<1>:d     r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r7.0<0;1,0>:ud    0xC:uw             
(W)     addc (1|M0)              r19.0<1>:ud   r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r5.0<1>:d     r29.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r12.0<1>:ud   r5.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r2.3<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r2.1<1>:ud    r7.0<0;1,0>:ud    0xD:uw             
(W)     or (1|M0)                r10.0<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@3}
(W)     shl (1|M0)               r6.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     add3 (1|M0)              r29.5<1>:ud   r3.0<0;0>:ud      r10.0<0;0>:ud     r1.1<0>:ud       {I@2}
(W)     addc (1|M0)              r14.0<1>:ud   r6.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r3.0<1>:d     r29.1<0;1,0>:d    r2.1<0;1,0>:d   
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r6.2<1>:d     r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r6.1<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     mach (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r7.1<1>:d     r6.2<0;1,0>:d     r6.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r29.4<1>:ud   r8.0<0;0>:ud      r7.1<0;0>:ud      r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r9.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r7.0<0;1,0>:ud    0xE:uw             
(W)     addc (1|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r2.1<1>:d     r29.1<0;1,0>:d    r7.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.1<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     shl (1|M0)               r9.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r9.1<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     mach (1|M0)              r12.0<1>:ud   r2.1<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r29.3<1>:ud   r6.0<0;0>:ud      r10.0<0;0>:ud     r1.1<0>:ud       {I@2}
(W)     shl (1|M0)               r3.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r7.0<0;1,0>:ud    0xF:uw             
(W)     shl (1|M0)               r3.2<1>:d     r12.0<0;1,0>:d    2:w               {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r3.0<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     or (1|M0)                r8.0<1>:d     r29.1<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r1.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r1.7<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r3.1<1>:ud    r11.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r4.0<1>:d     r3.2<0;1,0>:d     r3.1<0;1,0>:d    {I@2}
(W)     shl (1|M0)               r2.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r1.7<0;1,0>:d     0:w               {Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r10.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.2<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     add3 (1|M0)              r29.2<1>:ud   r5.0<0;0>:ud      r4.0<0;0>:ud      r1.1<0>:ud       {I@5}
(W)     addc (1|M0)              r4.0<1>:ud    r2.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn,I@5}
(W)     mov (8|M0)               r99.0<1>:w    0x76543210:v                              
(W)     or (1|M0)                r11.0<1>:d    r2.3<0;1,0>:d     r2.2<0;1,0>:d    {I@4}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (8|M0)               r99.8<1>:w    r99.0<1;1,0>:w    8:w               {I@3}
(W)     add3 (1|M0)              r101.6<1>:ud  r3.0<0;0>:ud      r11.0<0;0>:ud     r1.1<0>:ud       {I@2}
(~f0.0) goto (16|M0)                         L3472                  L3472                
L3072:
        mov (16|M0)              r96.0<1>:ud   0x0:ud                             
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:ud   0x0:ud                             
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        mov (16|M0)              r76.0<1>:ud   0x0:ud                             
        mov (16|M0)              r72.0<1>:ud   0x0:ud                             
        mov (16|M0)              r68.0<1>:ud   0x0:ud                             
        mov (16|M0)              r64.0<1>:ud   0x0:ud                             
        mov (16|M0)              r60.0<1>:ud   0x0:ud                             
        mov (16|M0)              r56.0<1>:ud   0x0:ud                             
        mov (16|M0)              r52.0<1>:ud   0x0:ud                             
        mov (16|M0)              r48.0<1>:ud   0x0:ud                             
        mov (16|M0)              r46.0<1>:ud   0x0:ud                             
        mov (16|M0)              r44.0<1>:ud   0x0:ud                             
        mov (16|M0)              r42.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r90.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r86.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r82.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r78.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r74.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r38.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L3472                  L6616                
L3472:
        join (16|M0)                         L6616                                
L3488:
        mov (16|M0)              r96.0<1>:ud   0x0:ud                             
        mov (16|M0)              r94.0<1>:ud   0x0:ud                             
        mov (16|M0)              r92.0<1>:ud   0x0:ud                             
        mov (16|M0)              r90.0<1>:ud   0x0:ud                             
        mov (16|M0)              r88.0<1>:ud   0x0:ud                             
        mov (16|M0)              r86.0<1>:ud   0x0:ud                             
        mov (16|M0)              r84.0<1>:ud   0x0:ud                             
        mov (16|M0)              r82.0<1>:ud   0x0:ud                             
        mov (16|M0)              r80.0<1>:ud   0x0:ud                             
        mov (16|M0)              r78.0<1>:ud   0x0:ud                             
        mov (16|M0)              r76.0<1>:ud   0x0:ud                             
        mov (16|M0)              r74.0<1>:ud   0x0:ud                              {F@7}
        mov (16|M0)              r72.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r70.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r68.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r66.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r64.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r62.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r60.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r58.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r56.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r54.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r52.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r50.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r48.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r40.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r46.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r38.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r44.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r36.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r42.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r103.0<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r103.1<1>:d   r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r103.2<1>:d   r13.0<0;1,0>:d                  
(W)     mov (1|M0)               r103.3<1>:d   r14.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.4<1>:d   r19.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.5<1>:d   r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.6<1>:d   r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.7<1>:d   r22.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.0<1>:d   r23.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.1<1>:d   r24.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.2<1>:d   r25.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.3<1>:d   r26.0<0;1,0>:d                  
(W)     mov (1|M0)               r101.4<1>:d   r27.0<0;1,0>:d                  
(W)     mov (1|M0)               r101.5<1>:d   r17.0<0;1,0>:d                  
(W)     mov (1|M0)               r101.3<1>:d   r18.0<0;1,0>:d                  
(W)     mov (2|M0)               r103.4<1>:d   r16.0<1;1,0>:d                  
(W)     mov (1|M0)               r101.2<1>:d   r15.0<0;1,0>:d                  
(W)     mov (1|M0)               r100.7<1>:d   0:w                              
L4128:
(W)     mov (1|M0)               r2.2<2>:f     r101.2<0;1,0>:f                  {I@2}
(W)     mov (1|M0)               r2.3<2>:d     r104.1<0;1,0>:d                 
(W)     addc (1|M0)              r108.0<1>:ud  r101.2<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (2|M0)               r3.0<1>:ud    r2.2<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r2.4<2>:d     r103.5<0;1,0>:d                 
(W)     send.ugm (1|M0)          r5       r3      null:0  0x0            0x0210C580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r2.5<2>:d     r104.0<0;1,0>:d                 
(W)     mov (1|M0)               r7.0<2>:d     r103.4<0;1,0>:d                 
(W)     mov (1|M0)               r7.1<2>:d     r103.7<0;1,0>:d                 
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r107.0<1>:ud  r103.5<0;1,0>:ud  0x20:ud              {AccWrEn}
(W)     mov (1|M0)               r8.0<2>:d     r102.3<0;1,0>:d                 
(W)     mov (1|M0)               r8.1<2>:d     r100.4<0;1,0>:d                 
(W)     mov (2|M0)               r4.0<1>:ud    r2.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r9.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@6}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r106.0<1>:ud  r103.4<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r6       r4      null:0  0x0            0x0210C580           {A@3,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r2.4<2>:d     r102.1<0;1,0>:d                 
(W)     mov (1|M0)               r2.5<2>:d     r100.2<0;1,0>:d                 
(W)     mov (2|M0)               r13.0<1>:f    r8.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r105.0<1>:ud  r101.3<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r15      r9      null:0  0x0            0x0220D580           {$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
(W)     mov (1|M0)               r7.3<2>:d     r103.6<0;1,0>:d                 
(W)     add (1|M0)               r103.7<1>:ud  r8.0<0;1,0>:ud    r103.7<0;1,0>:ud {I@4}
(W)     add (1|M0)               r103.6<1>:ud  r9.0<0;1,0>:ud    r103.6<0;1,0>:ud {I@3}
(W)     mov (1|M0)               r7.2<2>:d     r101.3<0;1,0>:d                 
(W)     mov (1|M0)               r7.4<2>:d     r101.5<0;1,0>:d                 
(W)     mov (1|M0)               r7.5<2>:d     r101.7<0;1,0>:d                 
(W)     mov (1|M0)               r7.6<2>:d     r101.4<0;1,0>:d                 
(W)     mov (1|M0)               r7.7<2>:d     r100.5<0;1,0>:d                 
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@5}
(W)     mov (1|M0)               r2.6<2>:d     r102.0<0;1,0>:d                 
(W)     send.ugm (1|M0)          r17      r10     null:0  0x0            0x0220D580           {A@2,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.7<2>:d     r100.1<0;1,0>:d                 
(W)     mov (1|M0)               r3.2<2>:d     r102.6<0;1,0>:d                  {$1.src}
(W)     mov (1|M0)               r3.3<2>:d     r29.7<0;1,0>:d                  
(W)     mov (1|M0)               r2.2<2>:f     r102.2<0;1,0>:f                 
(W)     mov (1|M0)               r2.3<2>:f     r100.3<0;1,0>:f                  {Compacted}
(W)     mov (2|M0)               r11.0<1>:ud   r7.4<1;1,0>:ud                  
(W)     mov (2|M0)               r12.0<1>:ud   r7.6<1;1,0>:ud                  
(W)     addc (1|M0)              r10.0<1>:ud   r101.5<0;1,0>:ud  0x40:ud              {AccWrEn,$4.src}
(W)     send.ugm (1|M0)          r23      r13     null:0  0x0            0x0220D580           {$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r19      r11     null:0  0x0            0x0220D580           {A@3,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r21      r12     null:0  0x0            0x0220D580           {A@2,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r14.0<1>:ud   r2.2<1;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$6.src}
(W)     send.ugm (1|M0)          r25      r14     null:0  0x0            0x0220D580           {A@2,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r101.1<1>:ud  r10.0<0;1,0>:ud                 
(W)     add (1|M0)               r101.7<1>:ud  r11.0<0;1,0>:ud   r101.7<0;1,0>:ud {I@2}
(W)     mov (1|M0)               r3.0<2>:d     r102.7<0;1,0>:d                 
(W)     mov (1|M0)               r3.1<2>:d     r100.0<0;1,0>:d                 
(W)     add (1|M0)               r104.0<1>:ud  r7.0<0;1,0>:ud    r104.0<0;1,0>:ud {Compacted}
        mov (16|M0)              r30.0<1>:d    r5.0<1;1,0>:uw                   {$1.dst}
(W)     mov (2|M0)               r5.0<1>:ud    r2.4<1;1,0>:ud                  
        shl (16|M0)              r30.0<1>:d    r30.0<1;1,0>:d    16:w               {Compacted,I@2}
(W)     send.ugm (1|M0)          r8       r5      null:0  0x0            0x0220D580           {A@2,$9} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r5.0<1>:ud    r3.2<1;1,0>:ud                   {$9.src}
(W)     mov (2|M0)               r7.0<1>:f     r3.0<1;1,0>:f                    {Compacted}
(W)     addc (1|M0)              r101.0<1>:ud  r101.4<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r3.4<2>:d     r102.5<0;1,0>:d                 
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r13.0<1>:ud   r102.3<0;1,0>:ud  0x40:ud              {AccWrEn,$5.src}
        mov (16|M0)              r32.0<1>:d    r6.0<1;1,0>:uw                   {$2.dst}
        shl (16|M0)              r32.0<1>:d    r32.0<1;1,0>:d    16:w               {Compacted,I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,$8.src}
(W)     send.ugm (1|M0)          r10      r6      null:0  0x0            0x0220D580           {A@2,$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r34.0<1>:f    r34.0<1;0>:f      r15.0<1;0>:f      r30.0<1>:f       {Compacted,$3.dst}
        mad (16|M0)              r42.0<1>:f    r42.0<1;0>:f      r15.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r15      r7      null:0  0x0            0x0220D580           {A@1,$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     addc (1|M0)              r28.0<1>:ud   r102.2<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r3.5<2>:d     r29.6<0;1,0>:d                  
(W)     mov (1|M0)               r3.6<2>:d     r102.4<0;1,0>:d                 
(W)     mov (1|M0)               r3.7<2>:d     r29.5<0;1,0>:d                  
(W)     add (1|M0)               r100.5<1>:ud  r12.0<0;1,0>:ud   r100.5<0;1,0>:ud
(W)     mov (1|M0)               r27.3<1>:ud   r13.0<0;1,0>:ud                 
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r102.1<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r4.2<2>:f     r103.2<0;1,0>:f                 
(W)     mov (1|M0)               r4.3<2>:f     r29.3<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.4<2>:d     r103.1<0;1,0>:d                 
(W)     mov (1|M0)               r4.5<2>:d     r29.2<0;1,0>:d                  
(W)     mov (1|M0)               r4.6<2>:d     r103.0<0;1,0>:d                 
(W)     mov (1|M0)               r4.7<2>:d     r101.6<0;1,0>:d                 
(W)     add (1|M0)               r104.1<1>:ud  r27.0<0;1,0>:ud   r104.1<0;1,0>:ud
(W)     mov (1|M0)               r4.0<2>:d     r103.3<0;1,0>:d                 
(W)     mov (1|M0)               r4.1<2>:d     r29.4<0;1,0>:d                  
(W)     add (1|M0)               r100.4<1>:ud  r14.0<0;1,0>:ud   r100.4<0;1,0>:ud
(W)     mov (2|M0)               r6.0<1>:ud    r3.4<1;1,0>:ud                   {$10.src}
(W)     mov (2|M0)               r7.0<1>:ud    r3.6<1;1,0>:ud                   {$11.src}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r27.0<1>:ud   r102.0<0;1,0>:ud  0x40:ud              {AccWrEn}
        mad (16|M0)              r36.0<1>:f    r36.0<1;0>:f      r17.0<1;0>:f      r30.0<1>:f       {Compacted,$4.dst}
        mad (16|M0)              r44.0<1>:f    r44.0<1;0>:f      r17.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     add (1|M0)               r100.3<1>:ud  r12.0<0;1,0>:ud   r100.3<0;1,0>:ud
(W)     mov (1|M0)               r27.1<1>:ud   r13.0<0;1,0>:ud                 
        mad (16|M0)              r50.0<1>:f    r50.0<1;0>:f      r23.0<1;0>:f      r30.0<1>:f       {Compacted,$5.dst}
        mad (16|M0)              r52.0<1>:f    r52.0<1;0>:f      r23.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r38.0<1>:f    r38.0<1;0>:f      r19.0<1;0>:f      r30.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              r46.0<1>:f    r46.0<1;0>:f      r19.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r40.0<1>:f    r40.0<1;0>:f      r21.0<1;0>:f      r30.0<1>:f       {Compacted,$7.dst}
        mad (16|M0)              r48.0<1>:f    r48.0<1;0>:f      r21.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r20      r6      null:0  0x0            0x0220D580           {A@1,$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r58.0<1>:f    r58.0<1;0>:f      r8.0<1;0>:f       r30.0<1>:f       {Compacted,$9.dst}
        mad (16|M0)              r60.0<1>:f    r60.0<1;0>:f      r8.0<1;0>:f       r32.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r8       r5      null:0  0x0            0x0220D580           {A@1,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,I@5}
(W)     send.ugm (1|M0)          r22      r7      null:0  0x0            0x0220D580           {$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r12.0<1>:f    r4.0<1;1,0>:f                    {Compacted,I@3}
(W)     mov (2|M0)               r13.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     mov (2|M0)               r6.0<1>:ud    r4.4<1;1,0>:ud                   {$12.src}
(W)     mov (2|M0)               r7.0<1>:ud    r4.6<1;1,0>:ud                   {$14.src}
(W)     addc (1|M0)              r18.0<1>:ud   r102.7<0;1,0>:ud  0x40:ud              {AccWrEn}
        mad (16|M0)              r54.0<1>:f    r54.0<1;0>:f      r25.0<1;0>:f      r30.0<1>:f       {Compacted,$8.dst}
        mad (16|M0)              r56.0<1>:f    r56.0<1;0>:f      r25.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     add (1|M0)               r100.1<1>:ud  r17.0<0;1,0>:ud   r100.1<0;1,0>:ud {I@5}
(W)     mov (1|M0)               r25.3<1>:ud   r18.0<0;1,0>:ud                  {A@1}
(W)     send.ugm (1|M0)          r17      r13     null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mad (16|M0)              r62.0<1>:f    r62.0<1;0>:f      r10.0<1;0>:f      r30.0<1>:f       {Compacted,$10.dst}
        mad (16|M0)              r64.0<1>:f    r64.0<1;0>:f      r10.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r10      r12     null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.allrd                           ($0,$15)                
(W)     send.ugm (1|M0)          r12      r7      null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r100.2<1>:ud  r14.0<0;1,0>:ud   r100.2<0;1,0>:ud
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r102.6<0;1,0>:ud  0x40:ud              {AccWrEn}
        mad (16|M0)              r66.0<1>:f    r66.0<1;0>:f      r15.0<1;0>:f      r30.0<1>:f       {Compacted,$11.dst}
        mad (16|M0)              r68.0<1>:f    r68.0<1;0>:f      r15.0<1;0>:f      r32.0<1>:f       {Compacted}
(W)     add (1|M0)               r100.0<1>:ud  r19.0<0;1,0>:ud   r100.0<0;1,0>:ud {Compacted,I@2}
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r15.0<1>:ud   r102.5<0;1,0>:ud  0x40:ud              {AccWrEn,F@1}
(W)     add (1|M0)               r100.7<1>:d   r100.7<0;1,0>:d   16:w              
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r102.4<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r25.2<1>:ud   r14.0<0;1,0>:ud                  {I@7}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r4.0<1>:ud    r103.3<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     add (1|M0)               r29.5<1>:ud   r3.0<0;1,0>:ud    r29.5<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r103.2<0;1,0>:ud  0x40:ud              {AccWrEn,$13.src}
(W)     add (1|M0)               r29.7<1>:ud   r19.0<0;1,0>:ud   r29.7<0;1,0>:ud 
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r14.0<1>:ud   r103.1<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     mov (1|M0)               r25.1<1>:ud   r15.0<0;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r100.7<0;1,0>:ud  r1.7<0;1,0>:ud  
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r19.0<1>:ud   r103.0<0;1,0>:ud  0x40:ud              {AccWrEn}
(W)     add (1|M0)               r29.6<1>:ud   r16.0<0;1,0>:ud   r29.6<0;1,0>:ud 
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r27.2<1>:ud   r28.0<0;1,0>:ud                 
(W)     mov (1|M0)               r19.3<1>:ud   r4.0<0;1,0>:ud                  
(W)     add (1|M0)               r29.4<1>:ud   r24.0<0;1,0>:ud   r29.4<0;1,0>:ud 
(W)     mov (1|M0)               r19.2<1>:ud   r5.0<0;1,0>:ud                  
(W)     add (1|M0)               r29.3<1>:ud   r3.0<0;1,0>:ud    r29.3<0;1,0>:ud 
(W)     mov (1|M0)               r19.1<1>:ud   r14.0<0;1,0>:ud                 
        mad (16|M0)              r70.0<1>:f    r70.0<1;0>:f      r8.0<1;0>:f       r30.0<1>:f       {Compacted,$13.dst}
        mad (16|M0)              r72.0<1>:f    r72.0<1;0>:f      r8.0<1;0>:f       r32.0<1>:f       {Compacted}
(W)     send.ugm (1|M0)          r8       r6      null:0  0x0            0x0220D580           {A@1,$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     add (1|M0)               r29.2<1>:ud   r15.0<0;1,0>:ud   r29.2<0;1,0>:ud  {I@7}
(W)     add (1|M0)               r101.6<1>:ud  r16.0<0;1,0>:ud   r101.6<0;1,0>:ud {I@7}
        mad (16|M0)              r74.0<1>:f    r74.0<1;0>:f      r20.0<1;0>:f      r30.0<1>:f       {Compacted,$12.dst}
        mad (16|M0)              r76.0<1>:f    r76.0<1;0>:f      r20.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r78.0<1>:f    r78.0<1;0>:f      r22.0<1;0>:f      r30.0<1>:f       {Compacted,$14.dst}
        mad (16|M0)              r80.0<1>:f    r80.0<1;0>:f      r22.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r86.0<1>:f    r86.0<1;0>:f      r17.0<1;0>:f      r30.0<1>:f       {Compacted,$15.dst}
        mad (16|M0)              r88.0<1>:f    r88.0<1;0>:f      r17.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r82.0<1>:f    r82.0<1;0>:f      r10.0<1;0>:f      r30.0<1>:f       {Compacted,$0.dst}
        mad (16|M0)              r84.0<1>:f    r84.0<1;0>:f      r10.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r94.0<1>:f    r94.0<1;0>:f      r12.0<1;0>:f      r30.0<1>:f       {Compacted,$1.dst}
        mad (16|M0)              r96.0<1>:f    r96.0<1;0>:f      r12.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (16|M0)              r90.0<1>:f    r90.0<1;0>:f      r8.0<1;0>:f       r30.0<1>:f       {Compacted,$2.dst}
        mad (16|M0)              r92.0<1>:f    r92.0<1;0>:f      r8.0<1;0>:f       r32.0<1>:f       {Compacted}
(~f0.1) goto (16|M0)                         L6616                  L6616                
L6472:
(W)     mov (4|M0)               r103.0<1>:f   r19.0<1;1,0>:f                   {I@4}
(W)     mov (4|M0)               r102.4<1>:d   r25.0<1;1,0>:d                  
(W)     mov (4|M0)               r102.0<1>:f   r27.0<1;1,0>:f                  
(W)     mov (2|M0)               r101.4<1>:d   r101.0<1;1,0>:d                 
(W)     mov (1|M0)               r101.3<1>:d   r105.0<0;1,0>:d                 
(W)     mov (1|M0)               r103.4<1>:d   r106.0<0;1,0>:d                 
(W)     mov (1|M0)               r103.5<1>:d   r107.0<0;1,0>:d                 
(W)     mov (1|M0)               r101.2<1>:d   r108.0<0;1,0>:d                 
(W)     jmpi                                 L4128                                
L6616:
        join (16|M0)                         L16608                                
L6632:
(W)     mul (1|M0)               acc0.0<1>:ud  r29.1<0;1,0>:ud   r2.0<0;1,0>:uw  
(W)     mach (1|M0)              r4.0<1>:ud    r29.1<0;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn}
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     cmp (16|M0)   (ne)f0.0   null<1>:d     r1.6<0;1,0>:d     r29.1<0;1,0>:d  
(W)     addc (1|M0)              r5.0<1>:ud    r3.0<0;1,0>:ud    r104.2<0;1,0>:ud {AccWrEn,I@2}
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shr (1|M0)               r2.3<1>:ud    r5.0<0;1,0>:ud    30:w              
(W)     add (1|M0)               r2.1<1>:ud    r6.0<0;1,0>:ud    r4.0<0;1,0>:ud   {Compacted,I@3}
(W)     mov (16|M0)              r4.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (16|M0)              r4.0<1>:f     r34.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r7.0<1>:d     r2.1<0;1,0>:d     2:w               {Compacted}
(W)     add (8|M0)               r6.0<1>:f     r4.0<1;1,0>:f     r5.0<1;1,0>:f    {Compacted,F@1}
(W)     or (1|M0)                r8.0<1>:d     r7.0<0;1,0>:d     r2.3<0;1,0>:d    {Compacted,I@1}
(W)     mov (4|M0)               r7.0<1>:ud    r6.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r10.0<1>:hf   0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r13.0<1>:ud   r2.2<0;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn}
(W)     add (4|M0)               r12.0<1>:f    r6.0<1;1,0>:f     r7.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              r11.0<1>:uw   r10.0<0;1,0>:uw   0x0:uw              {Compacted,F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r10.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r2.1<1>:f     r12.0<0;1,0>:f    r12.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r2.2<1>:f     r12.1<0;1,0>:f    r12.3<0;1,0>:f   {I@4}
        and (16|M0)   (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   acc2.0<1;1,0>:uw {I@3}
(W)     add3 (1|M0)              r29.3<1>:ud   r9.0<0;0>:ud      r8.0<0;0>:ud      r1.5<0>:ud       {I@2}
(W)     add (1|M0)               r100.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.0) goto (16|M0)                         L7064                  L7064                
L7024:
(W)     mov (1|M0)               r4.0<2>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r4      r100:1  0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7064:
        join (16|M0)                         L16608                                
L7080:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$3.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r42.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L7352                  L7352                
L7288:
(W)     addc (1|M0)              r3.0<1>:ud    r13.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r100:1  0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7352:
        join (16|M0)                         L16608                                
L7368:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$4.src}
        mov (16|M0)              r6.0<1>:f     r36.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r29.2<1>:d    r2.0<0;1,0>:d     2:w               {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x1:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x1:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     addc (1|M0)              r11.0<1>:ud   r13.0<0;1,0>:ud   r29.2<0;1,0>:ud  {AccWrEn,I@4}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     shr (1|M0)               r29.1<1>:ud   r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@4}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r100.0<1>:f   r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L7704                  L7704                
L7664:
(W)     mov (1|M0)               r4.0<2>:f     r11.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r100:1  0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7704:
        join (16|M0)                         L16608                                
L7720:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$5.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r44.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r100.0<1>:f   r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L7992                  L7992                
L7928:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r100:1  0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7992:
        join (16|M0)                         L16608                                
L8008:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$6.src}
        mov (16|M0)              r6.0<1>:f     r38.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x2:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r11.0<0;1,0>:ud   r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x2:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L8320                  L8320                
L8280:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8320:
        join (16|M0)                         L16608                                
L8336:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$7.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r46.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L8608                  L8608                
L8544:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8608:
        join (16|M0)                         L16608                                
L8624:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$8.src}
        mov (16|M0)              r6.0<1>:f     r40.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x3:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x3:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L8936                  L8936                
L8896:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L8936:
        join (16|M0)                         L16608                                
L8952:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$9.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r48.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L9224                  L9224                
L9160:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9224:
        join (16|M0)                         L16608                                
L9240:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$10.src}
        mov (16|M0)              r6.0<1>:f     r50.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x4:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x4:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L9552                  L9552                
L9512:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9552:
        join (16|M0)                         L16608                                
L9568:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r52.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L9840                  L9840                
L9776:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L9840:
        join (16|M0)                         L16608                                
L9856:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$12.src}
        mov (16|M0)              r6.0<1>:f     r54.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x5:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x5:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L10168                  L10168                
L10128:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10168:
        join (16|M0)                         L16608                                
L10184:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r56.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L10456                  L10456                
L10392:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10456:
        join (16|M0)                         L16608                                
L10472:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$14.src}
        mov (16|M0)              r6.0<1>:f     r58.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x6:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x6:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L10784                  L10784                
L10744:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L10784:
        join (16|M0)                         L16608                                
L10800:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r60.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L11072                  L11072                
L11008:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11072:
        join (16|M0)                         L16608                                
L11088:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$0.src}
        mov (16|M0)              r6.0<1>:f     r62.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x7:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x7:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L11400                  L11400                
L11360:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11400:
        join (16|M0)                         L16608                                
L11416:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$1.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r64.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L11688                  L11688                
L11624:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L11688:
        join (16|M0)                         L16608                                
L11704:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$2.src}
        mov (16|M0)              r6.0<1>:f     r66.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x8:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x8:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L12016                  L12016                
L11976:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12016:
        join (16|M0)                         L16608                                
L12032:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$3.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r68.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L12304                  L12304                
L12240:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12304:
        join (16|M0)                         L16608                                
L12320:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$4.src}
        mov (16|M0)              r6.0<1>:f     r70.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0x9:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0x9:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L12632                  L12632                
L12592:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12632:
        join (16|M0)                         L16608                                
L12648:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$5.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r72.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L12920                  L12920                
L12856:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L12920:
        join (16|M0)                         L16608                                
L12936:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$6.src}
        mov (16|M0)              r6.0<1>:f     r74.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0xA:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xA:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L13248                  L13248                
L13208:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13248:
        join (16|M0)                         L16608                                
L13264:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$7.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r76.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L13536                  L13536                
L13472:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13536:
        join (16|M0)                         L16608                                
L13552:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$8.src}
        mov (16|M0)              r6.0<1>:f     r78.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xB:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0xB:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L13864                  L13864                
L13824:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L13864:
        join (16|M0)                         L16608                                
L13880:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$9.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r80.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L14152                  L14152                
L14088:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14152:
        join (16|M0)                         L16608                                
L14168:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$10.src}
        mov (16|M0)              r6.0<1>:f     r82.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0xC:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xC:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L14480                  L14480                
L14440:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14480:
        join (16|M0)                         L16608                                
L14496:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$11.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r84.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L14768                  L14768                
L14704:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L14768:
        join (16|M0)                         L16608                                
L14784:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$12.src}
        mov (16|M0)              r6.0<1>:f     r86.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xD:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0xD:uw             
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f1.0)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L15096                  L15096                
L15056:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15096:
        join (16|M0)                         L16608                                
L15112:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r88.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L15384                  L15384                
L15320:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15384:
        join (16|M0)                         L16608                                
L15400:
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$14.src}
        mov (16|M0)              r6.0<1>:f     r90.0<1;1,0>:f                   {Compacted}
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r100.6<0;1,0>:ud  0xE:uw             
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r100.6<0;1,0>:ud  0xE:uw             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw              {F@2}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.3<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f1.0) goto (16|M0)                         L15712                  L15712                
L15672:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.3<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L15712:
        join (16|M0)                         L16608                                
L15728:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$15.src}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r92.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L16000                  L16000                
L15936:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.3<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16000:
        join (16|M0)                         L16608                                
L16016:
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xF:uw             
(W)     mov (1|M0)               r2.2<1>:hf    0x1:hf                             
(W)     mov (16|M0)              r6.0<1>:f     0.0:f                               {Compacted,$0.src}
        mov (16|M0)              r6.0<1>:f     r94.0<1;1,0>:f                   {Compacted}
(f0.0)  sel (16|M0)              r5.0<1>:uw    r2.2<0;1,0>:uw    0x0:uw              {Compacted,F@3}
(W)     add (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,F@1}
(W)     cmp (16|M0)   (gt)f0.0   null<1>:d     r100.6<0;1,0>:ud  0xF:uw             
(W)     addc (1|M0)              r100.0<1>:ud  r100.0<0;1,0>:ud  r29.2<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f0.1   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {F@1}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r99.0<1;1,0>:w    0:w              
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@3}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.2<0;1,0>:uw    0x0:uw             
(W)     add3 (1|M0)              r29.1<1>:ud   r3.0<0;0>:ud      r29.3<0;0>:ud     r29.1<0>:ud      {I@3}
(W)     add (1|M0)               r3.1<1>:f     r10.1<0;1,0>:f    r10.3<0;1,0>:f   {F@1}
(W)     add (1|M0)               r3.0<1>:f     r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,I@1}
        and (16|M0)   (ne)f0.1   null<1>:uw    acc0.0<1;1,0>:uw  r5.0<1;1,0>:uw  
(W)     add (1|M0)               r6.0<1>:f     r3.0<0;1,0>:f     r3.1<0;1,0>:f    {Compacted,F@1}
(~f0.0) goto (16|M0)                         L16320                  L16320                
L16280:
(W)     mov (1|M0)               r4.0<2>:f     r100.0<0;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r29.1<0;1,0>:d                  
(W)     send.ugm (1|M0)          null     r4      r6:1    0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16320:
        join (16|M0)                         L16608                                
L16336:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$1.src}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r29.0<0;1,0>:ud   r2.0<0;1,0>:ud  
        mov (16|M0)              r3.0<1>:f     r96.0<1;1,0>:f                   {Compacted,I@2}
(W)     mov (1|M0)               r8.0<1>:uw    0x1:uw                             
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,F@1}
(f1.1)  sel (16|M0)              acc0.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw              {I@1}
(f0.1)  sel (16|M0)              acc2.0<1>:uw  r8.0<0;1,0>:uw    0x0:uw             
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        and (16|M0)   (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.1<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.2<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r12.0<1>:f    r2.1<0;1,0>:f     r2.2<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L16608                  L16608                
L16544:
(W)     addc (1|M0)              r3.0<1>:ud    r100.0<0;1,0>:ud  0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r29.1<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          null     r6      r12:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L16608:
        join (16|M0)                         L16624                                
L16624:
(W)     mov (8|M0)               r127.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L16648:
(W)     mov (16|M0)              null<1>:ud    0x7B417689:ud                             
(W)     mov (16|M0)              null<1>:ud    0x72D39CCF:ud                             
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
        illegal                
