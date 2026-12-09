L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r82.6<0;1,0>:ud   r3.0<0;1,0>:ud   {$1.dst}
(~f0.0) goto (16|M0)                         L4344                  L4344                
L384:
(W)     mul (1|M0)               acc0.0<1>:d   r82.6<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r82.6<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r83.0<1>:d    r2.0<0;1,0>:d     r82.1<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r4.0<1>:d     r5.2<0;1,0>:d     -1:w               {Compacted}
(W)     add (8|M0)               r3.8<1>:w     r3.0<1;1,0>:w     8:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r83.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:d     r83.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        sel (16|M0)   (lt)f0.0   r8.0<1>:ud    r3.0<1;1,0>:uw    r4.0<0;1,0>:ud   {I@3}
        add (16|M0)              r10.0<1>:d    r3.0<1;1,0>:uw    16:w              
(W)     add (1|M0)               r4.1<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
        add (16|M0)              r8.0<1>:d     r6.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@3}
        sel (16|M0)   (lt)f0.0   r12.0<1>:ud   r10.0<1;1,0>:ud   r4.0<0;1,0>:ud   {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r4.2<0;1,0>:uw   {Compacted,I@2}
        add (16|M0)              r12.0<1>:d    r6.0<0;1,0>:d     r12.0<1;1,0>:d   {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r4.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r9.0<1;1,0>:d     r4.2<0;1,0>:uw  
        mach (8|M8)              r9.0<1>:d     r9.0<1;1,0>:d     r4.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r4.2<0;1,0>:uw   {Compacted,I@4}
        mach (8|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r4.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r13.0<1;1,0>:d    r4.2<0;1,0>:uw  
        mach (8|M8)              r13.0<1>:d    r13.0<1;1,0>:d    r4.1<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (16|M0)              r84.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@6}
        shl (16|M0)              r88.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@3}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        shl (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r12.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (16|M0)         r14      r8      null:0  a0.0        0x24401500           {ExBSO,A@2,$3} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (16|M0)         r18      r12     null:0  a0.0        0x24401500           {ExBSO,A@1,$4} // wr:2+0, rd:4; load.ugm.d32x2.a32.bss[a0.0]
        cmp (16|M0)   (gt)f1.1   null<1>:d     r5.2<0;1,0>:ud    r3.0<1;1,0>:uw  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r10.0<1;1,0>:ud   r5.2<0;1,0>:ud  
(W)     mov (16|M0)              r24.0<1>:f    -inf:f                               {Compacted}
(W)     mov (1|M0)               r83.1<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r96.0<1>:d    r1.0<1;1,0>:uw                  
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.1<0;1,0>:ud    r96.0<1;1,0>:ud  {I@1}
(f1.1)  sel (16|M0)              acc0.0<1>:f   r14.0<1;1,0>:f    -inf:f               {Compacted,$3.dst}
(f1.0)  sel (16|M0)              acc2.0<1>:f   r18.0<1;1,0>:f    -inf:f               {Compacted,$4.dst}
        sel (16|M0)   (ge)f0.0   r24.0<1>:f    acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
(W)     sel (8|M0)    (ge)f0.0   r2.0<1>:f     r24.0<1;1,0>:f    r25.0<1;1,0>:f   {F@1}
        cmp (16|M0)   (ne)f1.0   r86.0<1>:f    acc0.0<1;1,0>:f   -inf:f              
(W)     mov (4|M0)               r4.0<1>:ud    r2.4<1;1,0>:ud                   {F@2}
        cmp (16|M0)   (ne)f0.1   r90.0<1>:f    acc2.0<1;1,0>:f   -inf:f              
(W)     sel (4|M0)    (ge)f0.0   r26.0<1>:f    r2.0<1;1,0>:f     r4.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r27.0<1>:ud   r26.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r28.0<1>:f    r26.0<1;1,0>:f    r27.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r28.0<0;1,0>:f    r28.1<0;1,0>:f   {F@1}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted,F@1}
        mul (16|M0)              r8.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (16|M0)         r92.0<1>:f    r8.0<1;1,0>:f                    {@1,$5}
(W)     mad (1|M0)               r3.0<1>:f     r83.1<0;0>:f      r92.0<0;0>:f      r16.0<0>:f       {Compacted,$5.dst}
        add (16|M0)              acc0.0<1>:f   acc2.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r10.0<1>:f    r3.0<0;0>:f       r92.1<0;0>:f      r16.1<0>:f       {F@2}
        mul (16|M0)              r28.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mad (1|M0)               r11.0<1>:f    r10.0<0;0>:f      r92.2<0;0>:f      r16.2<0>:f       {F@2}
        math.exp (16|M0)         r94.0<1>:f    r28.0<1;1,0>:f                   {@2,$6}
(W)     mad (1|M0)               r12.0<1>:f    r11.0<0;0>:f      r92.3<0;0>:f      r16.3<0>:f       {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r12.0<0;0>:f      r92.4<0;0>:f      r16.4<0>:f       {F@1}
(W)     mad (1|M0)               r4.0<1>:f     r2.0<0;0>:f       r92.5<0;0>:f      r16.5<0>:f       {F@1}
(W)     mad (1|M0)               r13.0<1>:f    r4.0<0;0>:f       r92.6<0;0>:f      r16.6<0>:f       {F@1}
(W)     mad (1|M0)               r24.0<1>:f    r13.0<0;0>:f      r92.7<0;0>:f      r16.7<0>:f       {F@1}
(W)     mad (1|M0)               r25.0<1>:f    r24.0<0;0>:f      r93.0<0;0>:f      r17.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r26.0<1>:f    r25.0<0;0>:f      r93.1<0;0>:f      r17.1<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r26.0<0;0>:f      r93.2<0;0>:f      r17.2<0>:f       {F@1}
(W)     mad (1|M0)               r9.0<1>:f     r8.0<0;0>:f       r93.3<0;0>:f      r17.3<0>:f       {F@1}
(W)     mad (1|M0)               r3.0<1>:f     r9.0<0;0>:f       r93.4<0;0>:f      r17.4<0>:f       {F@1}
(W)     mad (1|M0)               r10.0<1>:f    r3.0<0;0>:f       r93.5<0;0>:f      r17.5<0>:f       {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r10.0<0;0>:f      r93.6<0;0>:f      r17.6<0>:f       {F@1}
(W)     mad (1|M0)               r4.0<1>:f     r2.0<0;0>:f       r93.7<0;0>:f      r17.7<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mad (1|M0)               r11.0<1>:f    r4.0<0;0>:f       r94.0<0;0>:f      r20.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r12.0<1>:f    r11.0<0;0>:f      r94.1<0;0>:f      r20.1<0>:f       {F@1}
(W)     mad (1|M0)               r13.0<1>:f    r12.0<0;0>:f      r94.2<0;0>:f      r20.2<0>:f       {F@1}
(W)     mad (1|M0)               r24.0<1>:f    r13.0<0;0>:f      r94.3<0;0>:f      r20.3<0>:f       {F@1}
(W)     mad (1|M0)               r8.0<1>:f     r24.0<0;0>:f      r94.4<0;0>:f      r20.4<0>:f       {F@1}
(W)     mad (1|M0)               r25.0<1>:f    r8.0<0;0>:f       r94.5<0;0>:f      r20.5<0>:f       {F@1}
(W)     mad (1|M0)               r5.7<1>:f     r25.0<0;0>:f      r94.6<0;0>:f      r20.6<0>:f       {F@1}
(W)     mad (1|M0)               r9.0<1>:f     r5.7<0;0>:f       r94.7<0;0>:f      r20.7<0>:f       {F@1}
(W)     mad (1|M0)               r3.0<1>:f     r9.0<0;0>:f       r95.0<0;0>:f      r21.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r26.0<1>:f    r3.0<0;0>:f       r95.1<0;0>:f      r21.1<0>:f       {F@1}
(W)     mad (1|M0)               r10.0<1>:f    r26.0<0;0>:f      r95.2<0;0>:f      r21.2<0>:f       {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r10.0<0;0>:f      r95.3<0;0>:f      r21.3<0>:f       {F@1}
(W)     mad (1|M0)               r4.0<1>:f     r2.0<0;0>:f       r95.4<0;0>:f      r21.4<0>:f       {F@1}
(W)     mad (1|M0)               r11.0<1>:f    r4.0<0;0>:f       r95.5<0;0>:f      r21.5<0>:f       {F@1}
(W)     mad (1|M0)               r12.0<1>:f    r11.0<0;0>:f      r95.6<0;0>:f      r21.6<0>:f       {F@1}
(W)     mad (1|M0)               r83.2<1>:f    r12.0<0;0>:f      r95.7<0;0>:f      r21.7<0>:f       {F@1}
(~f0.0) goto (16|M0)                         L4344                  L4344                
L1528:
(W)     shl (1|M0)               r2.0<1>:d     r83.0<0;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r83.3<1>:f    r83.2<0;1,0>:f                   {$7}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     mov (1|M0)               r83.4<1>:d    r84.0<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r98.0<1>:d    r3.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r83.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted,$7.dst}
(W)     mov (1|M0)               r83.5<1>:d    r86.0<0;1,0>:d                  
(W)     mov (1|M0)               r83.6<1>:d    r84.1<0;1,0>:d                  
(W)     mov (1|M0)               r83.7<1>:d    r86.1<0;1,0>:d                  
(W)     mov (1|M0)               r98.1<1>:d    r84.2<0;1,0>:d                  
(W)     mov (1|M0)               r98.2<1>:f    r86.2<0;1,0>:f                  
(W)     mov (1|M0)               r98.3<1>:f    r84.3<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r98.4<1>:d    r86.3<0;1,0>:d                  
(W)     mov (1|M0)               r98.5<1>:d    r84.4<0;1,0>:d                  
(W)     mov (1|M0)               r98.6<1>:d    r86.4<0;1,0>:d                  
(W)     mov (1|M0)               r98.7<1>:d    r84.5<0;1,0>:d                  
(W)     mov (1|M0)               r99.1<1>:d    r86.5<0;1,0>:d                  
(W)     mov (1|M0)               r99.2<1>:d    r84.6<0;1,0>:d                  
(W)     mov (1|M0)               r99.3<1>:d    r86.6<0;1,0>:d                  
(W)     mov (1|M0)               r99.4<1>:d    r84.7<0;1,0>:d                  
(W)     mov (1|M0)               r99.5<1>:d    r86.7<0;1,0>:d                  
(W)     mov (1|M0)               r99.6<1>:d    r85.0<0;1,0>:d                  
(W)     mov (1|M0)               r99.7<1>:d    r87.0<0;1,0>:d                  
(W)     mov (1|M0)               r100.0<1>:d   r85.1<0;1,0>:d                  
(W)     mov (1|M0)               r100.1<1>:f   r87.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r100.2<1>:f   r85.2<0;1,0>:f                  
(W)     mov (1|M0)               r100.3<1>:d   r87.2<0;1,0>:d                  
(W)     mov (1|M0)               r100.4<1>:d   r85.3<0;1,0>:d                  
(W)     mov (1|M0)               r100.5<1>:d   r87.3<0;1,0>:d                  
(W)     mov (1|M0)               r100.6<1>:d   r85.4<0;1,0>:d                  
(W)     mov (1|M0)               r100.7<1>:d   r87.4<0;1,0>:d                  
(W)     mov (1|M0)               r101.0<1>:d   r85.5<0;1,0>:d                  
(W)     mov (1|M0)               r101.1<1>:d   r87.5<0;1,0>:d                  
(W)     mov (1|M0)               r101.2<1>:d   r85.6<0;1,0>:d                  
(W)     mov (1|M0)               r101.3<1>:d   r87.6<0;1,0>:d                  
(W)     mov (1|M0)               r101.4<1>:d   r85.7<0;1,0>:d                  
(W)     mov (1|M0)               r101.5<1>:d   r87.7<0;1,0>:d                  
(W)     mov (1|M0)               r101.6<1>:d   r88.0<0;1,0>:d                  
(W)     mov (1|M0)               r101.7<1>:d   r90.0<0;1,0>:d                  
(W)     mov (1|M0)               r102.0<1>:d   r88.1<0;1,0>:d                  
(W)     mov (1|M0)               r102.1<1>:f   r90.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r102.2<1>:f   r88.2<0;1,0>:f                  
(W)     mov (1|M0)               r102.3<1>:d   r90.2<0;1,0>:d                  
(W)     mov (1|M0)               r102.4<1>:d   r88.3<0;1,0>:d                  
(W)     mov (1|M0)               r102.5<1>:d   r90.3<0;1,0>:d                  
(W)     mov (1|M0)               r102.6<1>:d   r88.4<0;1,0>:d                  
(W)     mov (1|M0)               r102.7<1>:d   r90.4<0;1,0>:d                  
(W)     mov (1|M0)               r103.0<1>:d   r88.5<0;1,0>:d                  
(W)     mov (1|M0)               r103.1<1>:d   r90.5<0;1,0>:d                  
(W)     mov (1|M0)               r103.2<1>:d   r88.6<0;1,0>:d                  
(W)     mov (1|M0)               r103.3<1>:d   r90.6<0;1,0>:d                  
(W)     mov (1|M0)               r103.4<1>:d   r88.7<0;1,0>:d                  
(W)     mov (1|M0)               r103.5<1>:d   r90.7<0;1,0>:d                  
(W)     mov (1|M0)               r103.6<1>:d   r89.0<0;1,0>:d                  
(W)     mov (1|M0)               r103.7<1>:d   r91.0<0;1,0>:d                  
(W)     mov (1|M0)               r104.0<1>:d   r89.1<0;1,0>:d                  
(W)     mov (1|M0)               r104.1<1>:f   r91.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r104.2<1>:f   r89.2<0;1,0>:f                  
(W)     mov (1|M0)               r104.3<1>:d   r91.2<0;1,0>:d                  
(W)     mov (1|M0)               r104.4<1>:d   r89.3<0;1,0>:d                  
(W)     mov (1|M0)               r104.5<1>:d   r91.3<0;1,0>:d                  
(W)     mov (1|M0)               r104.6<1>:d   r89.4<0;1,0>:d                  
(W)     mov (1|M0)               r104.7<1>:d   r91.4<0;1,0>:d                  
(W)     mov (1|M0)               r105.0<1>:d   r89.5<0;1,0>:d                  
(W)     mov (1|M0)               r105.1<1>:d   r91.5<0;1,0>:d                  
(W)     mov (1|M0)               r105.2<1>:d   r89.6<0;1,0>:d                  
(W)     mov (1|M0)               r105.3<1>:d   r91.6<0;1,0>:d                  
(W)     mov (1|M0)               r105.4<1>:d   r89.7<0;1,0>:d                  
(W)     mov (1|M0)               r105.5<1>:d   r91.7<0;1,0>:d                  
(W)     mov (4|M0)               r106.0<1>:f   r92.0<1;1,0>:f                  
(W)     mov (4|M0)               r106.4<1>:f   r92.4<1;1,0>:f                  
(W)     mov (4|M0)               r107.0<1>:f   r93.0<1;1,0>:f                  
(W)     mov (4|M0)               r107.4<1>:f   r93.4<1;1,0>:f                  
(W)     mov (4|M0)               r108.0<1>:f   r94.0<1;1,0>:f                  
(W)     mov (4|M0)               r108.4<1>:f   r94.4<1;1,0>:f                  
(W)     mov (4|M0)               r109.0<1>:f   r95.0<1;1,0>:f                  
(W)     mov (4|M0)               r109.4<1>:f   r95.4<1;1,0>:f                  
(W)     mach (1|M0)              r99.0<1>:d    r83.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
L2720:
        shl (16|M0)              r2.0<1>:d     r96.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     r83.4<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     r83.6<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r10      r6      null:0  a0.2        0x24200500           {ExBSO,A@2,$9} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        send.ugm (16|M0)         r14      r8      null:0  a0.2        0x24200500           {ExBSO,A@1,$10} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     r98.1<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r18      r12     null:0  a0.2        0x24200500           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     r98.3<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r22      r16     null:0  a0.2        0x24200500           {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     r98.5<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r26      r20     null:0  a0.2        0x24200500           {ExBSO,A@1,$13} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r24.0<1>:d    r2.0<1;1,0>:d     r98.7<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r30      r24     null:0  a0.2        0x24200500           {ExBSO,A@1,$14} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r28.0<1>:d    r2.0<1;1,0>:d     r99.2<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r34      r28     null:0  a0.2        0x24200500           {ExBSO,A@1,$15} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r32.0<1>:d    r2.0<1;1,0>:d     r99.4<0;1,0>:d   {Compacted}
        send.ugm (16|M0)         r36      r32     null:0  a0.2        0x24200500           {ExBSO,A@1,$0} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     r99.6<0;1,0>:d   {Compacted,$9.src}
        send.ugm (16|M0)         r38      r6      null:0  a0.2        0x24200500           {ExBSO,A@1,$1} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     r100.0<0;1,0>:d  {Compacted,$10.src}
        send.ugm (16|M0)         r40      r8      null:0  a0.2        0x24200500           {ExBSO,A@1,$2} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     r100.2<0;1,0>:d  {Compacted,$11.src}
        send.ugm (16|M0)         r42      r12     null:0  a0.2        0x24200500           {ExBSO,A@1,$3} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     r100.4<0;1,0>:d  {Compacted,$12.src}
        send.ugm (16|M0)         r44      r16     null:0  a0.2        0x24200500           {ExBSO,A@1,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     r100.6<0;1,0>:d  {Compacted,$13.src}
        send.ugm (16|M0)         r46      r20     null:0  a0.2        0x24200500           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r24.0<1>:d    r2.0<1;1,0>:d     r101.0<0;1,0>:d  {Compacted,$14.src}
        send.ugm (16|M0)         r48      r24     null:0  a0.2        0x24200500           {ExBSO,A@1,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r28.0<1>:d    r2.0<1;1,0>:d     r101.2<0;1,0>:d  {Compacted,$15.src}
        send.ugm (16|M0)         r50      r28     null:0  a0.2        0x24200500           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r32.0<1>:d    r2.0<1;1,0>:d     r101.4<0;1,0>:d  {Compacted,$0.src}
        send.ugm (16|M0)         r52      r32     null:0  a0.2        0x24200500           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     r101.6<0;1,0>:d  {Compacted,$1.src}
        send.ugm (16|M0)         r54      r6      null:0  a0.2        0x24200500           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     r102.0<0;1,0>:d  {Compacted,$2.src}
        send.ugm (16|M0)         r56      r8      null:0  a0.2        0x24200500           {ExBSO,A@1,$10} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$3.src}
        add (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     r102.2<0;1,0>:d  {Compacted,F@7}
        send.ugm (16|M0)         r58      r12     null:0  a0.2        0x24200500           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r16.0<1>:d    r2.0<1;1,0>:d     r102.4<0;1,0>:d  {Compacted,$4.src}
        send.ugm (16|M0)         r60      r16     null:0  a0.2        0x24200500           {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     r102.6<0;1,0>:d  {Compacted,$5.src}
        send.ugm (16|M0)         r62      r20     null:0  a0.2        0x24200500           {ExBSO,A@1,$13} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r24.0<1>:d    r2.0<1;1,0>:d     r103.0<0;1,0>:d  {Compacted,$6.src}
        send.ugm (16|M0)         r32      r24     null:0  a0.2        0x24200500           {ExBSO,A@1,$14} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r64.0<1>:d    r2.0<1;1,0>:d     r103.2<0;1,0>:d  {Compacted}
        send.ugm (16|M0)         r8       r64     null:0  a0.2        0x24200500           {ExBSO,A@1,$15} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r68.0<1>:d    r2.0<1;1,0>:d     r103.4<0;1,0>:d  {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        and (16|M0)              r28.0<1>:d    r10.0<1;1,0>:d    r83.5<0;1,0>:d   {Compacted,$9.dst}
        send.ugm (16|M0)         r16      r68     null:0  a0.2        0x24200500           {ExBSO,A@2,$0} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r72.0<1>:d    r2.0<1;1,0>:d     r103.6<0;1,0>:d  {Compacted}
        and (16|M0)              r66.0<1>:d    r14.0<1;1,0>:d    r83.7<0;1,0>:d   {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   r83.1<0;0>:f      r28.0<1;0>:f      r106.0<0>:f      {Compacted,A@3}
        send.ugm (16|M0)         r76      r72     null:0  a0.2        0x24200500           {ExBSO,A@2,$1} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        and (16|M0)              r70.0<1>:d    r18.0<1;1,0>:d    r98.2<0;1,0>:d   {Compacted,$11.dst}
        add (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     r104.0<0;1,0>:d  {Compacted,$13.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r106.1<0>:f      {Compacted,I@3}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r78      r20     null:0  a0.2        0x24200500           {ExBSO,$2} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (16|M0)              r74.0<1>:d    r22.0<1;1,0>:d    r98.4<0;1,0>:d   {Compacted,$12.dst}
        add (16|M0)              r64.0<1>:d    r98.0<0;1,0>:d    r96.0<1;1,0>:d   {Compacted,$15.src}
        add (16|M0)              r28.0<1>:d    r2.0<1;1,0>:d     r104.2<0;1,0>:d  {Compacted,F@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r106.2<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r22      r28     null:0  a0.2        0x24200500           {ExBSO,$3} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        and (16|M0)              r14.0<1>:d    r26.0<1;1,0>:d    r98.6<0;1,0>:d   {Compacted,$13.dst}
        add (16|M0)              r66.0<1>:d    r2.0<1;1,0>:d     r104.4<0;1,0>:d  {Compacted,F@2}
        shl (16|M0)              r64.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r106.3<0>:f      {Compacted}
        send.ugm (16|M0)         r10      r66     null:0  a0.2        0x24200500           {ExBSO,A@2,$4} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r26.0<1>:d    r2.0<1;1,0>:d     r104.6<0;1,0>:d  {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r106.4<0>:f      {Compacted}
        send.ugm (16|M0)         r14      r64     null:0  a0.0        0x24200500           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (16|M0)         r24      r26     null:0  a0.2        0x24200500           {ExBSO,$6} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        and (16|M0)              r18.0<1>:d    r30.0<1;1,0>:d    r99.1<0;1,0>:d   {Compacted,$14.dst}
        add (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     r105.0<0;1,0>:d  {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$11.src}
        and (16|M0)              r12.0<1>:d    r34.0<1;1,0>:d    r99.3<0;1,0>:d   {Compacted,$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r106.5<0>:f      {Compacted,I@3}
        send.ugm (16|M0)         r18      r20     null:0  a0.2        0x24200500           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r6.0<1>:d     r2.0<1;1,0>:d     r105.2<0;1,0>:d  {Compacted,$9.src}
        and (16|M0)              r70.0<1>:d    r36.0<1;1,0>:d    r99.5<0;1,0>:d   {Compacted,$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r106.6<0>:f      {Compacted,I@3}
        send.ugm (16|M0)         r12      r6      null:0  a0.2        0x24200500           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        add (16|M0)              r36.0<1>:d    r2.0<1;1,0>:d     r105.4<0;1,0>:d  {Compacted}
        send.ugm (16|M0)         r64      r36     null:0  a0.2        0x24200500           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.2]
        and (16|M0)              r30.0<1>:d    r38.0<1;1,0>:d    r99.7<0;1,0>:d   {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r106.7<0>:f      {Compacted}
        and (16|M0)              r34.0<1>:d    r40.0<1;1,0>:d    r100.1<0;1,0>:d  {Compacted,$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r107.0<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.src}
        and (16|M0)              r66.0<1>:d    r42.0<1;1,0>:d    r100.3<0;1,0>:d  {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r107.1<0>:f      {Compacted,I@2}
        and (16|M0)              r80.0<1>:d    r44.0<1;1,0>:d    r100.5<0;1,0>:d  {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r107.2<0>:f      {Compacted,I@2}
        and (16|M0)              r38.0<1>:d    r46.0<1;1,0>:d    r100.7<0;1,0>:d  {Compacted,$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:f      r107.3<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.src}
        and (16|M0)              r72.0<1>:d    r48.0<1;1,0>:d    r101.1<0;1,0>:d  {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r107.4<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.src}
        and (16|M0)              r28.0<1>:d    r50.0<1;1,0>:d    r101.3<0;1,0>:d  {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r72.0<1;0>:f      r107.5<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        and (16|M0)              r30.0<1>:d    r52.0<1;1,0>:d    r101.5<0;1,0>:d  {Compacted,F@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r107.6<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        and (16|M0)              r34.0<1>:d    r54.0<1;1,0>:d    r101.7<0;1,0>:d  {Compacted,F@6}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r107.7<0>:f      {Compacted,I@2}
        and (16|M0)              r36.0<1>:d    r56.0<1;1,0>:d    r102.1<0;1,0>:d  {Compacted,$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r108.0<0>:f      {Compacted,I@2}
        and (16|M0)              r44.0<1>:d    r58.0<1;1,0>:d    r102.3<0;1,0>:d  {Compacted,$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r108.1<0>:f      {Compacted,I@2}
        and (16|M0)              r46.0<1>:d    r60.0<1;1,0>:d    r102.5<0;1,0>:d  {Compacted,$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r108.2<0>:f      {Compacted,I@2}
        and (16|M0)              r48.0<1>:d    r62.0<1;1,0>:d    r102.7<0;1,0>:d  {Compacted,$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r108.3<0>:f      {Compacted,I@2}
        and (16|M0)              r50.0<1>:d    r32.0<1;1,0>:d    r103.1<0;1,0>:d  {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r108.4<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.dst}
        and (16|M0)              r28.0<1>:d    r8.0<1;1,0>:d     r103.3<0;1,0>:d  {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r108.5<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        and (16|M0)              r30.0<1>:d    r16.0<1;1,0>:d    r103.5<0;1,0>:d  {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r108.6<0>:f      {Compacted,I@2}
        and (16|M0)              r40.0<1>:d    r76.0<1;1,0>:d    r103.7<0;1,0>:d  {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r108.7<0>:f      {Compacted,I@2}
        and (16|M0)              r42.0<1>:d    r78.0<1;1,0>:d    r104.1<0;1,0>:d  {Compacted,$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r109.0<0>:f      {Compacted,I@2}
        sync.nop                             null                             {Compacted,$3.dst}
        and (16|M0)              r44.0<1>:d    r22.0<1;1,0>:d    r104.3<0;1,0>:d  {Compacted,F@7}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r109.1<0>:f      {Compacted,I@2}
        and (16|M0)              r32.0<1>:d    r10.0<1;1,0>:d    r104.5<0;1,0>:d  {Compacted,$4.dst}
        mul (16|M0)              r8.0<1>:f     r14.0<1;1,0>:f    -1.442695e+00:f               {$5.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r109.2<0>:f      {Compacted,I@2}
        and (16|M0)              r2.0<1>:d     r24.0<1;1,0>:d    r104.7<0;1,0>:d  {Compacted,$6.dst}
        math.exp (16|M0)         r6.0<1>:f     r8.0<1;1,0>:f                    {@2,$10}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r32.0<1;0>:f      r109.3<0>:f      {Compacted,I@2}
        and (16|M0)              r28.0<1>:d    r18.0<1;1,0>:d    r105.1<0;1,0>:d  {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r2.0<1;0>:f       r109.4<0>:f      {Compacted,I@2}
        and (16|M0)              r34.0<1>:d    r12.0<1;1,0>:d    r105.3<0;1,0>:d  {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r109.5<0>:f      {Compacted,I@2}
        add (16|M0)              r6.0<1>:f     r6.0<1;1,0>:f     1.0:f               {Compacted,$10.dst}
        and (16|M0)              r22.0<1>:d    r64.0<1;1,0>:d    r105.5<0;1,0>:d  {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r34.0<1;0>:f      r109.6<0>:f      {Compacted,I@2}
        math.inv (16|M0)         r6.0<1>:f     r6.0<1;1,0>:f                    {@2,$11}
        add (16|M0)              r14.0<1>:d    r99.0<0;1,0>:d    r96.0<1;1,0>:d   {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r109.7<0>:f      {Compacted,I@2}
        add (16|M0)              r96.0<1>:d    r96.0<1;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r83.3<0;1,0>:f   {Compacted}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r96.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        shl (16|M0)              r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        mul (16|M0)              r26.0<1>:f    acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,$11.dst}
        send.ugm (16|M0)         null     r14     r26:2   a0.0        0x24000504           {ExBSO,A@1,$8} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  goto.b (16|M0)                       L4344                  L2720                
L4344:
        join (16|M0)                         L4360                                
L4360:
(W)     mov (8|M0)               r127.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4384:
(W)     mov (16|M0)              null<1>:ud    0x539937F0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x60570893:ud                             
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
