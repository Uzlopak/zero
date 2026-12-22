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
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               r2.4<1>:d     r4.8<0;1,0>:ub                   {A@1}
(W)     shl (1|M0)               r16.3<1>:d    r4.1<0;1,0>:d     4:w              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     shl (1|M0)               r6.7<1>:d     r2.4<0;1,0>:d     3:w               {I@2}
        mov (8|M0)               r2.0<1>:w     0x76543210:v                              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.3<0;1,0>:ud   r5.4<0;1,0>:ud   {I@3}
(W)     and (1|M0)               r2.5<1>:d     r6.7<0;1,0>:d     24:w               {I@3}
        add (8|M0)               r114.0<1>:d   r2.5<0;1,0>:d     r2.0<1;1,0>:w    {I@1}
(W)     mov (1|M0)               r2.0<1>:f     r114.0<0;1,0>:f                  {Compacted,I@1}
(~f0.0) goto (8|M0)                          L24480                  L24480                
L448:
(W)     shr (1|M0)               r17.3<1>:ud   r2.4<0;1,0>:ud    2:w              
(W)     shl (1|M0)               r17.4<1>:d    r4.6<0;1,0>:d     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r17.3<0;1,0>:d    r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r16.0<1>:d    r17.3<0;1,0>:d    r5.5<0;1,0>:d   
(W)     add (1|M0)               r6.7<1>:d     r5.4<0;1,0>:d     -r16.3<0;1,0>:d 
(W)     add3 (1|M0)              r16.0<1>:d    r16.0<0;0>:d      r17.4<0;0>:d      r2.0<0>:d        {A@1}
(W)     sel (1|M0)    (lt)f0.0   r17.2<1>:ud   r6.7<0;1,0>:ud    0x10:uw              {I@2}
(W)     shr (1|M0)               r6.7<1>:ud    r16.0<0;1,0>:ud   3:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r16.0<1>:ud   r6.7<0;1,0>:ud    0x6A0:uw              {I@2}
(W)     add (1|M0)               r13.1<1>:d    r17.2<0;1,0>:d    -1:w              
(W)     add (1|M0)               r6.7<1>:d     r6.0<0;1,0>:d     r16.0<0;1,0>:d   {Compacted,I@2}
(W)     add3 (1|M0)              r16.0<1>:d    r6.0<0;0>:d       r16.0<0;0>:d      1664:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r16.3<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     send.ugm (1|M0)          r2       r16     null:0  a0.0        0x2210B500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     cmp (1|M0)    (ne)f0.1   r16.0<1>:d    r13.1<0;1,0>:d    0:w               {$3.src}
(W)     mach (1|M0)              r31.0<1>:ud   r16.3<0;1,0>:ud   r5.6<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r16.1<1>:ud   r13.1<0;1,0>:ud   0xE:uw             
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r16.0<1>:d    -r16.0<0;1,0>:d                  {I@3}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     or (1|M0)                r2.4<1>:d     r16.0<0;1,0>:d    r16.3<0;1,0>:d   {I@1}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x2:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r30.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x3:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r29.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x4:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r28.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x5:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r27.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x6:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r26.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x7:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r25.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x8:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r24.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0x9:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r23.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0xA:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r22.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0xB:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r21.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0xC:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r20.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r13.1<0;1,0>:ud   0xD:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r17.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.0<0;1,0>:d   {I@3}
(W)     sel (1|M0)    (lt)f0.0   r13.1<1>:ud   r13.1<0;1,0>:ud   0xF:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r16.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r16.1<0;1,0>:d  
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r13.0<1>:ud   r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     or (1|M0)                r2.4<1>:d     r16.3<0;1,0>:d    r13.1<0;1,0>:d  
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r5.12<0;1,0>:uw  {I@1}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r16.2<1>:d    0:w                              
        mov (8|M0)               r109.0<1>:f   r2.0<1;1,0>:hf                  
(W)     mach (1|M0)              r110.0<1>:ud  r2.4<0;1,0>:ud    r5.6<0;1,0>:ud  
L1840:
(W)     shl (1|M0)               r13.1<1>:d    r16.2<0;1,0>:d    6:w               {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r2.0<1>:d     r13.1<0;0>:d      r6.7<0;0>:d       1536:w               {A@1}
(W)     shl (1|M0)               r17.1<1>:d    r16.2<0;1,0>:d    9:w              
(W)     shl (1|M0)               r16.7<1>:d    r16.2<0;1,0>:d    8:w              
(W)     send.ugm (1|M0)          r11      r2      null:0  a0.0        0x2220D500           {ExBSO,A@3,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     shl (1|M0)               r16.6<1>:d    r16.2<0;1,0>:d    7:w              
(W)     mov (1|M0)               r16.1<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r13.7<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r16.5<1>:d    8:w                              
(W)     mov (1|M0)               r16.4<1>:d    16:w                              
(W)     mov (1|M0)               r13.6<1>:d    0:w                              
L2024:
(W)     shl (1|M0)               r17.6<1>:d    r13.6<0;1,0>:d    6:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r17.5<1>:d    r16.7<0;1,0>:d    r17.6<0;1,0>:d   {I@2}
(W)     or (1|M0)                r2.1<1>:d     r17.1<0;1,0>:d    r17.6<0;1,0>:d   {$4.src}
(W)     add3 (1|M0)              r2.0<1>:d     r17.5<0;0>:d      r6.7<0;0>:d       1024:w               {I@2}
(W)     shl (1|M0)               r17.5<1>:d    r13.6<0;1,0>:d    3:w              
(W)     send.ugm (1|M0)          r9       r2      null:0  a0.0        0x2220D500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     r2.1<0;1,0>:d    {$5.src}
(W)     or (1|M0)                r13.3<1>:d    r16.6<0;1,0>:d    r17.5<0;1,0>:d   {I@2}
(W)     send.ugm (1|M0)          r18      r2      null:0  a0.0        0x2220D500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add3 (1|M0)              r2.0<1>:d     r6.7<0;0>:d       r2.1<0;0>:d       256:w               {$6.src}
(W)     add (1|M0)               r17.5<1>:d    r13.3<0;1,0>:d    r31.0<0;1,0>:d   {I@2}
(W)     send.ugm (1|M0)          r14      r2      null:0  a0.0        0x2220D500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     add (1|M0)               r17.6<1>:d    r13.3<0;1,0>:d    r30.0<0;1,0>:d  
(W)     add (1|M0)               r17.7<1>:d    r13.3<0;1,0>:d    r29.0<0;1,0>:d  
(W)     add (1|M0)               r20.1<1>:d    r13.3<0;1,0>:d    r28.0<0;1,0>:d  
(W)     add (1|M0)               r20.2<1>:d    r13.3<0;1,0>:d    r27.0<0;1,0>:d  
(W)     add (1|M0)               r20.3<1>:d    r13.3<0;1,0>:d    r26.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r20.4<1>:d    r13.3<0;1,0>:d    r25.0<0;1,0>:d  
(W)     add (1|M0)               r20.5<1>:d    r13.3<0;1,0>:d    r24.0<0;1,0>:d  
(W)     add (1|M0)               r20.6<1>:d    r13.3<0;1,0>:d    r23.0<0;1,0>:d  
(W)     add (1|M0)               r20.7<1>:d    r13.3<0;1,0>:d    r22.0<0;1,0>:d  
(W)     add (1|M0)               r21.1<1>:d    r13.3<0;1,0>:d    r21.0<0;1,0>:d  
(W)     add (1|M0)               r21.2<1>:d    r13.3<0;1,0>:d    r20.0<0;1,0>:d  
(W)     add (1|M0)               r21.3<1>:d    r13.3<0;1,0>:d    r17.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r21.4<1>:d    r13.3<0;1,0>:d    r16.0<0;1,0>:d  
(W)     add (1|M0)               r21.5<1>:d    r13.3<0;1,0>:d    r13.0<0;1,0>:d  
(W)     add (1|M0)               r21.6<1>:d    r13.3<0;1,0>:d    r110.0<0;1,0>:d 
(W)     or (1|M0)                r13.2<1>:d    r13.3<0;1,0>:d    32:w              
(W)     shl (1|M0)               r23.1<1>:d    r17.5<0;1,0>:d    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r22.7<1>:d    r17.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r22.6<1>:d    r17.7<0;1,0>:d    2:w              
(W)     shl (1|M0)               r22.5<1>:d    r20.1<0;1,0>:d    2:w              
(W)     shl (1|M0)               r22.4<1>:d    r20.2<0;1,0>:d    2:w              
(W)     shl (1|M0)               r22.3<1>:d    r20.3<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r22.2<1>:d    r20.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r22.1<1>:d    r20.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r21.7<1>:d    r20.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r17.5<1>:d    r21.6<0;1,0>:d    2:w              
(W)     add (1|M0)               r23.2<1>:d    r13.2<0;1,0>:d    r28.0<0;1,0>:d  
(W)     add (1|M0)               r23.3<1>:d    r13.2<0;1,0>:d    r27.0<0;1,0>:d  
(W)     add (1|M0)               r23.4<1>:d    r13.2<0;1,0>:d    r26.0<0;1,0>:d  
(W)     add (1|M0)               r23.5<1>:d    r13.2<0;1,0>:d    r25.0<0;1,0>:d  
(W)     add (1|M0)               r23.6<1>:d    r13.2<0;1,0>:d    r24.0<0;1,0>:d  
(W)     add (1|M0)               r23.7<1>:d    r13.2<0;1,0>:d    r23.0<0;1,0>:d  
(W)     add (1|M0)               r24.1<1>:d    r13.2<0;1,0>:d    r22.0<0;1,0>:d  
(W)     shl (1|M0)               r17.6<1>:d    r21.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r17.7<1>:d    r21.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r20.1<1>:d    r21.3<0;1,0>:d    2:w              
(W)     shl (1|M0)               r20.2<1>:d    r21.2<0;1,0>:d    2:w              
(W)     shl (1|M0)               r20.3<1>:d    r21.1<0;1,0>:d    2:w              
(W)     shl (1|M0)               r20.4<1>:d    r20.7<0;1,0>:d    2:w              
(W)     add (1|M0)               r20.5<1>:d    r13.2<0;1,0>:d    r31.0<0;1,0>:d  
(W)     add (1|M0)               r20.6<1>:d    r13.2<0;1,0>:d    r30.0<0;1,0>:d  
(W)     add (1|M0)               r20.7<1>:d    r13.2<0;1,0>:d    r29.0<0;1,0>:d  
(W)     add (1|M0)               r44.0<1>:d    r23.1<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r43.0<1>:d    r22.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r42.0<1>:d    r22.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r41.0<1>:d    r22.5<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r40.0<1>:d    r22.4<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r39.0<1>:d    r22.3<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r38.0<1>:d    r22.2<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r37.0<1>:d    r22.1<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r36.0<1>:d    r21.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r2.0<1>:d     r17.5<0;1,0>:d    r5.7<0;1,0>:d    {$7.src}
(W)     shl (1|M0)               r3.6<1>:d     r23.2<0;1,0>:d    2:w               {$1.dst}
(W)     shl (1|M0)               r3.5<1>:d     r23.3<0;1,0>:d    2:w              
(W)     shl (1|M0)               r3.4<1>:d     r23.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r3.3<1>:d     r23.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r3.2<1>:d     r23.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r3.0<1>:d     r23.7<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r24.1<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r17.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r8.0<1>:d     r17.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r32.0<1>:d    r20.1<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r33.0<1>:d    r20.2<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r34.0<1>:d    r20.3<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r35.0<1>:d    r20.4<0;1,0>:d    r5.7<0;1,0>:d   
(W)     shl (1|M0)               r3.7<1>:d     r20.7<0;1,0>:d    2:w              
(W)     shl (1|M0)               r17.5<1>:d    r20.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r17.6<1>:d    r20.5<0;1,0>:d    2:w              
(W)     send.ugm (1|M0)          r93      r44     null:0  a0.0        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r89      r43     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r88      r42     null:0  a0.0        0x2210C500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r85      r41     null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r84      r40     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r81      r39     null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r38     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r77      r37     null:0  a0.0        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r36     null:0  a0.0        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r2      null:0  a0.0        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r7      null:0  a0.0        0x2210C500           {ExBSO,A@7,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r8      null:0  a0.0        0x2210C500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r32     null:0  a0.0        0x2210C500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r33     null:0  a0.0        0x2210C500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r34     null:0  a0.0        0x2210C500           {ExBSO,A@5,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r35     null:0  a0.0        0x2210C500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r3.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(W)     add (1|M0)               r37.0<1>:d    r17.6<0;1,0>:d    r5.7<0;1,0>:d    {I@2}
(W)     add (1|M0)               r36.0<1>:d    r17.5<0;1,0>:d    r5.7<0;1,0>:d    {$0.src}
(W)     add (1|M0)               r2.0<1>:d     r3.1<0;1,0>:d     r5.7<0;1,0>:d    {$1.src}
(W)     add (1|M0)               r7.0<1>:d     r3.2<0;1,0>:d     r5.7<0;1,0>:d    {$2.src}
(W)     add (1|M0)               r8.0<1>:d     r3.3<0;1,0>:d     r5.7<0;1,0>:d    {$3.src}
(W)     add (1|M0)               r32.0<1>:d    r3.4<0;1,0>:d     r5.7<0;1,0>:d    {$4.src}
(W)     add (1|M0)               r33.0<1>:d    r3.5<0;1,0>:d     r5.7<0;1,0>:d    {$5.src}
(W)     add (1|M0)               r34.0<1>:d    r3.6<0;1,0>:d     r5.7<0;1,0>:d    {$6.src}
(W)     add (1|M0)               r35.0<1>:d    r3.7<0;1,0>:d     r5.7<0;1,0>:d    {$7.src}
(W)     send.ugm (1|M0)          r53      r37     null:0  a0.0        0x2210C500           {ExBSO,A@7,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r36     null:0  a0.0        0x2210C500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r40      r7      null:0  a0.0        0x2210C500           {ExBSO,A@6,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r41      r8      null:0  a0.0        0x2210C500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r44      r32     null:0  a0.0        0x2210C500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r33     null:0  a0.0        0x2210C500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r34     null:0  a0.0        0x2210C500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r49      r35     null:0  a0.0        0x2210C500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r3      null:0  a0.0        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r36      r2      null:0  a0.0        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     4:w               {Compacted,$5.dst}
        shl (8|M0)               r32.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,$12.src}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     808464432:d               {I@2}
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r18.0<1;0>:ud     r13.7<0;0>:ud     r8.0<1>:ud       {A@1} // s0&s1|s2
        sync.nop                             null                             {Compacted,$7.dst}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r14.0<1;0>:ud     r13.7<0;0>:ud     r32.0<1>:ud      {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     1616928864:d               {I@2}
        shl (8|M0)               r57.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r2.0<1>:d     r32.0<1;1,0>:d    1616928864:d               {I@3}
        sync.nop                             null                             {Compacted,$13.src}
        xor (8|M0)               r33.0<2>:b    r7.0<4;1,0>:b     -128:w               {I@3}
        xor (8|M0)               r34.0<2>:b    r7.1<4;1,0>:b     -128:w               {$14.src}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    808464432:d               {I@4}
        shl (8|M0)               r32.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        xor (8|M0)               r38.0<2>:b    r2.0<4;1,0>:b     -128:w               {I@5}
        mov (8|M0)               r33.0<4>:ub   r33.0<2;1,0>:ub                  {I@5}
        xor (8|M0)               r42.0<2>:b    r7.2<4;1,0>:b     -128:w              
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r19.0<1;0>:ud     r13.7<0;0>:ud     r57.0<1>:ud      {I@5} // s0&s1|s2
        and (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    808464432:d               {I@5}
        mov (8|M0)               r63.0<4>:ub   r38.0<2;1,0>:ub                  {I@5}
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r35.0<1>:f    r33.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r33.0<4>:ub   r34.0<2;1,0>:ub                  {F@1}
        xor (8|M0)               r34.0<2>:b    r2.1<4;1,0>:b     -128:w              
        xor (8|M0)               r39.0<2>:b    r7.3<4;1,0>:b     -128:w              
        mov (8|M0)               r55.0<4>:ub   r42.0<2;1,0>:ub                  {I@7}
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    1616928864:d               {I@7}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r15.0<1;0>:ud     r13.7<0;0>:ud     r32.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r63.0<1>:f    r63.0<4;1,0>:b                   {I@7}
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      r35.0<1;0>:f      r93.0<0>:f       {Compacted,$8.dst}
        mov (8|M0)               r38.0<1>:f    r33.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r34.0<4>:ub   r34.0<2;1,0>:ub                  {I@5}
        mad (8|M0)               acc1.0<1>:f   r16.1<0;0>:f      r35.0<1;0>:f      r89.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r35.0<1;0>:f      r88.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r35.0<1;0>:f      r85.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r62.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r84.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r61.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r81.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r59.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r80.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r58.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r77.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r54.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r76.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r51.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r73.0<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r72.0<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r69.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r46.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r68.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r43.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r64.0<0>:f       {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               r42.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r60.0<0>:f       {Compacted,I@4}
        mad (8|M0)               r35.0<1>:f    r16.1<0;0>:f      r35.0<1;0>:f      r56.0<0>:f       {Compacted,$1.dst}
        xor (8|M0)               r33.0<2>:b    r2.2<4;1,0>:b     -128:w              
        mov (8|M0)               r83.0<1>:f    r55.0<4;1,0>:b                  
        mov (8|M0)               r8.0<1>:d     r57.0<1;1,0>:d                   {I@4}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1616928864:d               {I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r93.1<0>:f       {Compacted}
        mov (8|M0)               r55.0<4>:ub   r39.0<2;1,0>:ub                  {F@2}
        xor (8|M0)               r57.0<2>:b    r57.0<4;1,0>:b    -128:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r89.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r88.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r85.1<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r62.0<1;0>:f      r38.0<1;0>:f      r84.1<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r61.0<1;0>:f      r38.0<1;0>:f      r81.1<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r59.0<1;0>:f      r38.0<1;0>:f      r80.1<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r58.0<1;0>:f      r38.0<1;0>:f      r77.1<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r54.0<1;0>:f      r38.0<1;0>:f      r76.1<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r51.0<1;0>:f      r38.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r50.0<1;0>:f      r38.0<1;0>:f      r72.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r47.0<1;0>:f      r38.0<1;0>:f      r69.1<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r46.0<1;0>:f      r38.0<1;0>:f      r68.1<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r43.0<1;0>:f      r38.0<1;0>:f      r64.1<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r42.0<1;0>:f      r38.0<1;0>:f      r60.1<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r35.0<1;0>:f      r38.0<1;0>:f      r56.1<0>:f       {Compacted}
        xor (8|M0)               r58.0<2>:b    r2.3<4;1,0>:b     -128:w               {F@7}
        mov (8|M0)               r62.0<1>:f    r34.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r59.0<4>:ub   r33.0<2;1,0>:ub                  {I@6}
        mad (8|M0)               r51.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r53.0<0>:f       {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r3.0<1>:d     r32.0<1;1,0>:d                   {I@5}
        mad (8|M0)               r92.0<1>:f    acc0.0<1;0>:f     r83.0<1;0>:f      r93.2<0>:f       {Compacted}
        mov (8|M0)               r55.0<1>:f    r55.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r57.0<4>:ub   r57.0<2;1,0>:ub                  {I@4}
        mad (8|M0)               r113.0<1>:f   acc1.0<1;0>:f     r83.0<1;0>:f      r89.2<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:f      r88.2<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    acc3.0<1;0>:f     r83.0<1;0>:f      r85.2<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r120.0<1;0>:f     r83.0<1;0>:f      r84.2<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r83.0<1;0>:f      r81.2<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r83.0<1;0>:f      r80.2<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r83.0<1;0>:f      r77.2<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r83.0<1;0>:f      r76.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r83.0<1;0>:f      r73.2<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r83.0<1;0>:f      r72.2<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r83.0<1;0>:f      r69.2<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r83.0<1;0>:f      r68.2<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r83.0<1;0>:f      r64.2<0>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   r90.0<1;0>:f      r83.0<1;0>:f      r60.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r83.0<1;0>:f      r56.2<0>:f       {Compacted}
        mov (8|M0)               r58.0<4>:ub   r58.0<2;1,0>:ub                  {I@4}
        mad (8|M0)               acc1.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r52.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r49.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r48.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r45.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r42.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r44.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r39.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r41.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r38.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r40.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r35.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r37.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r34.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r36.0<0>:f       {Compacted,$1.dst}
        xor (8|M0)               r33.0<2>:b    r8.1<4;1,0>:b     -128:w              
        mov (8|M0)               r59.0<1>:f    r59.0<4;1,0>:b                   {I@5}
        xor (8|M0)               r32.0<2>:b    r32.0<4;1,0>:b    -128:w              
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r62.0<1;0>:f      r53.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r45.1<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r62.0<1;0>:f      r44.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r62.0<1;0>:f      r41.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r62.0<1;0>:f      r40.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r62.0<1;0>:f      r37.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r62.0<1;0>:f      r36.1<0>:f       {Compacted,F@7}
(W)     shl (1|M0)               r13.5<1>:d    r13.6<0;1,0>:d    2:w              
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      r55.0<1;0>:f      r93.3<0>:f       {Compacted}
        xor (8|M0)               r90.0<2>:b    r8.2<4;1,0>:b     -128:w              
        mov (8|M0)               r87.0<1>:f    r57.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r58.0<1>:f    r58.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r33.0<4>:ub   r33.0<2;1,0>:ub                  {I@4}
        mov (8|M0)               r32.0<4>:ub   r32.0<2;1,0>:ub                  {I@4}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r59.0<1;0>:f      r53.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r59.0<1;0>:f      r49.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r45.2<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r59.0<1;0>:f      r44.2<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r59.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r59.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r59.0<1;0>:f      r37.2<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r59.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r113.0<1;0>:f     r55.0<1;0>:f      r89.3<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r112.0<1;0>:f     r55.0<1;0>:f      r88.3<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r55.0<1;0>:f      r85.3<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r55.0<1;0>:f      r84.3<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r55.0<1;0>:f      r81.3<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r55.0<1;0>:f      r80.3<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r55.0<1;0>:f      r77.3<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r55.0<1;0>:f      r76.3<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r55.0<1;0>:f      r73.3<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r55.0<1;0>:f      r72.3<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r55.0<1;0>:f      r69.3<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r55.0<1;0>:f      r68.3<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r55.0<1;0>:f      r64.3<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r111.0<1;0>:f     r55.0<1;0>:f      r60.3<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r54.0<1;0>:f      r55.0<1;0>:f      r56.3<0>:f       {Compacted}
        xor (8|M0)               r54.0<2>:b    r3.1<4;1,0>:b     -128:w               {F@1}
        xor (8|M0)               r7.0<2>:b     r8.3<4;1,0>:b     -128:w              
(W)     and (1|M0)               r13.4<1>:d    r13.5<0;1,0>:d    8:w               {I@6}
        mov (8|M0)               r122.0<1>:f   r32.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r58.0<1;0>:f      r53.3<0>:f       {Compacted}
        mov (8|M0)               r111.0<1>:f   r33.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r52.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r58.0<1;0>:f      r44.3<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r58.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r58.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r58.0<1;0>:f      r37.3<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r58.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r92.0<1;0>:f      r87.0<1;0>:f      r93.4<0>:f       {Compacted,I@2}
        mov (8|M0)               r32.0<4>:ub   r54.0<2;1,0>:ub                 
        mov (8|M0)               r33.0<4>:ub   r90.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r87.0<1;0>:f      r89.4<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r83.0<1;0>:f      r87.0<1;0>:f      r88.4<0>:f       {Compacted,I@1}
        mad (8|M0)               r92.0<1>:f    r82.0<1;0>:f      r87.0<1;0>:f      r85.4<0>:f       {Compacted}
        mad (8|M0)               r116.0<1>:f   r79.0<1;0>:f      r87.0<1;0>:f      r84.4<0>:f       {Compacted}
        mad (8|M0)               r117.0<1>:f   r78.0<1;0>:f      r87.0<1;0>:f      r81.4<0>:f       {Compacted}
        mad (8|M0)               r118.0<1>:f   r75.0<1;0>:f      r87.0<1;0>:f      r80.4<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r74.0<1;0>:f      r87.0<1;0>:f      r77.4<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r87.0<1;0>:f      r76.4<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r87.0<1;0>:f      r73.4<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r87.0<1;0>:f      r72.4<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r87.0<1;0>:f      r69.4<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r87.0<1;0>:f      r68.4<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r87.0<1;0>:f      r64.4<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r87.0<1;0>:f      r60.4<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r55.0<1;0>:f      r87.0<1;0>:f      r56.4<0>:f       {Compacted}
        xor (8|M0)               r55.0<2>:b    r3.2<4;1,0>:b     -128:w               {F@1}
        xor (8|M0)               r2.0<2>:b     r3.3<4;1,0>:b     -128:w              
(W)     bfn.0xF8 (1|M0)          r2.4<1>:ud    r13.5<0;0>:ud     r16.5<0;0>:ud     r16.4<0>:ud      // s0&s1|s2
        mov (8|M0)               r7.0<4>:ub    r7.0<2;1,0>:ub                  
        mad (8|M0)               r50.0<1>:f    acc1.0<1;0>:f     r122.0<1;0>:f     r52.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    acc2.0<1;0>:f     r122.0<1;0>:f     r49.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r122.0<1;0>:f     r48.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    acc0.0<1;0>:f     r122.0<1;0>:f     r45.4<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r122.0<1;0>:f     r44.4<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r122.0<1;0>:f     r41.4<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r122.0<1;0>:f     r40.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r122.0<1;0>:f     r37.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r122.0<1;0>:f     r36.4<0>:f       {Compacted}
        shr (8|M0)               r54.0<1>:ud   r11.0<1;1,0>:ud   r13.4<0;1,0>:d   {$4.dst}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r111.0<1;0>:f     r93.5<0>:f       {Compacted}
        mov (8|M0)               r123.0<1>:f   r32.0<4;1,0>:b                  
        mov (8|M0)               r75.0<1>:f    r33.0<4;1,0>:b                  
        mad (8|M0)               r3.0<1>:f     r51.0<1;0>:f      r122.0<1;0>:f     r53.4<0>:f       {Compacted,A@4}
        mov (8|M0)               r32.0<4>:ub   r55.0<2;1,0>:ub                  {F@3}
        mad (8|M0)               acc2.0<1>:f   r86.0<1;0>:f      r111.0<1;0>:f     r89.5<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r90.0<1;0>:f      r111.0<1;0>:f     r88.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r92.0<1;0>:f      r111.0<1;0>:f     r85.5<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r116.0<1;0>:f     r111.0<1;0>:f     r84.5<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r117.0<1;0>:f     r111.0<1;0>:f     r81.5<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r118.0<1;0>:f     r111.0<1;0>:f     r80.5<0>:f       {Compacted}
        mad (8|M0)               r112.0<1>:f   r74.0<1;0>:f      r111.0<1;0>:f     r77.5<0>:f       {Compacted}
        mad (8|M0)               r113.0<1>:f   r71.0<1;0>:f      r111.0<1;0>:f     r76.5<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r111.0<1;0>:f     r73.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r111.0<1;0>:f     r72.5<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r111.0<1;0>:f     r69.5<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r111.0<1;0>:f     r68.5<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r111.0<1;0>:f     r64.5<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r111.0<1;0>:f     r60.5<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r111.0<1;0>:f     r56.5<0>:f       {Compacted}
        mov (8|M0)               r7.0<1>:f     r7.0<4;1,0>:b                    {I@3}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r123.0<1;0>:f     r52.5<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r123.0<1;0>:f     r49.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r123.0<1;0>:f     r48.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r123.0<1;0>:f     r45.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r123.0<1;0>:f     r44.5<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r123.0<1;0>:f     r41.5<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r123.0<1;0>:f     r40.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r123.0<1;0>:f     r37.5<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r123.0<1;0>:f     r36.5<0>:f       {Compacted}
        mov (8|M0)               r51.0<1>:f    r54.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r75.0<1;0>:f      r93.6<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       r123.0<1;0>:f     r53.5<0>:f       {Compacted}
        mov (8|M0)               r126.0<1>:f   r32.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:f      r89.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r75.0<1;0>:f      r88.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r75.0<1;0>:f      r85.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r86.0<1;0>:f      r75.0<1;0>:f      r84.6<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r90.0<1;0>:f      r75.0<1;0>:f      r81.6<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r92.0<1;0>:f      r75.0<1;0>:f      r80.6<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r112.0<1;0>:f     r75.0<1;0>:f      r77.6<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r113.0<1;0>:f     r75.0<1;0>:f      r76.6<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r70.0<1;0>:f      r75.0<1;0>:f      r73.6<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r67.0<1;0>:f      r75.0<1;0>:f      r72.6<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r75.0<1;0>:f      r69.6<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r75.0<1;0>:f      r68.6<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r75.0<1;0>:f      r64.6<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r75.0<1;0>:f      r60.6<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r75.0<1;0>:f      r56.6<0>:f       {Compacted}
        mov (8|M0)               r32.0<4>:ub   r2.0<2;1,0>:ub                  
        shr (8|M0)               r67.0<1>:ud   r11.0<1;1,0>:ud   r2.4<0;1,0>:d    {F@6}
        mul (8|M0)               r51.0<1>:f    r109.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r7.0<1;0>:f       r93.7<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    acc2.0<1;0>:f     r7.0<1;0>:f       r89.7<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    acc3.0<1;0>:f     r7.0<1;0>:f       r88.7<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc0.0<1;0>:f     r7.0<1;0>:f       r85.7<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    acc1.0<1;0>:f     r7.0<1;0>:f       r84.7<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r79.0<1;0>:f      r7.0<1;0>:f       r81.7<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r82.0<1;0>:f      r7.0<1;0>:f       r80.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r83.0<1;0>:f      r7.0<1;0>:f       r77.7<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r86.0<1;0>:f      r7.0<1;0>:f       r76.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r90.0<1;0>:f      r7.0<1;0>:f       r73.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r92.0<1;0>:f      r7.0<1;0>:f       r72.7<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r66.0<1;0>:f      r7.0<1;0>:f       r69.7<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r65.0<1;0>:f      r7.0<1;0>:f       r68.7<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r61.0<1;0>:f      r7.0<1;0>:f       r64.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r57.0<1;0>:f      r7.0<1;0>:f       r60.7<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r87.0<1;0>:f      r7.0<1;0>:f       r56.7<0>:f       {Compacted}
        mov (8|M0)               r54.0<1>:f    r67.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r7.0<1>:f     r3.0<1;0>:f       r126.0<1;0>:f     r53.6<0>:f       {Compacted}
        mov (8|M0)               r66.0<1>:f    r32.0<4;1,0>:b                  
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r126.0<1;0>:f     r52.6<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r126.0<1;0>:f     r49.6<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r46.0<1;0>:f      r126.0<1;0>:f     r48.6<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r126.0<1;0>:f     r45.6<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r42.0<1;0>:f      r126.0<1;0>:f     r44.6<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r39.0<1;0>:f      r126.0<1;0>:f     r41.6<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r38.0<1;0>:f      r126.0<1;0>:f     r40.6<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r35.0<1;0>:f      r126.0<1;0>:f     r37.6<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r34.0<1;0>:f      r126.0<1;0>:f     r36.6<0>:f       {Compacted}
(W)     add (1|M0)               r24.2<1>:d    r13.2<0;1,0>:d    r21.0<0;1,0>:d  
(W)     add (1|M0)               r17.7<1>:d    r13.2<0;1,0>:d    r16.0<0;1,0>:d  
(W)     add (1|M0)               r20.1<1>:d    r13.2<0;1,0>:d    r110.0<0;1,0>:d 
(W)     add (1|M0)               r20.2<1>:d    r13.2<0;1,0>:d    r13.0<0;1,0>:d  
(W)     add (1|M0)               r17.6<1>:d    r13.2<0;1,0>:d    r17.0<0;1,0>:d  
(W)     add (1|M0)               r17.5<1>:d    r13.2<0;1,0>:d    r20.0<0;1,0>:d  
(W)     or (1|M0)                r2.7<1>:d     r13.3<0;1,0>:d    64:w              
        mad (8|M0)               r8.0<1>:f     r91.0<1;0>:f      r8.0<1;0>:f       r51.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r94.0<1;0>:f      r33.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r95.0<1;0>:f      r88.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r96.0<1;0>:f      r89.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r97.0<1;0>:f      r93.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r98.0<1;0>:f      r120.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r99.0<1;0>:f      r121.0<1;0>:f     r51.0<1>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r100.0<1;0>:f     r77.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r101.0<1;0>:f     r76.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r102.0<1;0>:f     r73.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r103.0<1;0>:f     r72.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r104.0<1;0>:f     r69.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r105.0<1;0>:f     r65.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r106.0<1;0>:f     r61.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r107.0<1;0>:f     r57.0<1;0>:f      r51.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r108.0<1;0>:f     r56.0<1;0>:f      r51.0<1>:f       {Compacted}
        mul (8|M0)               r46.0<1>:f    r109.0<1;1,0>:f   r54.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r7.0<1;0>:f       r66.0<1;0>:f      r53.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r50.0<1;0>:f      r66.0<1;0>:f      r52.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r47.0<1;0>:f      r66.0<1;0>:f      r49.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r55.0<1;0>:f      r66.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r43.0<1;0>:f      r66.0<1;0>:f      r45.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r60.0<1;0>:f      r66.0<1;0>:f      r44.7<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r68.0<1;0>:f      r66.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r70.0<1;0>:f      r66.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r71.0<1;0>:f      r66.0<1;0>:f      r37.7<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r74.0<1;0>:f      r66.0<1;0>:f      r36.7<0>:f       {Compacted}
(W)     shl (1|M0)               r13.1<1>:d    r24.2<0;1,0>:d    2:w               {I@7}
(W)     shl (1|M0)               r20.3<1>:d    r17.6<0;1,0>:d    2:w               {I@4}
(W)     shl (1|M0)               r20.4<1>:d    r17.5<0;1,0>:d    2:w               {I@4}
(W)     add (1|M0)               r2.6<1>:d     r2.7<0;1,0>:d     r27.0<0;1,0>:d   {I@4}
(W)     add (1|M0)               r2.5<1>:d     r2.7<0;1,0>:d     r26.0<0;1,0>:d  
(W)     add (1|M0)               r2.3<1>:d     r2.7<0;1,0>:d     r25.0<0;1,0>:d  
(W)     add (1|M0)               r2.2<1>:d     r2.7<0;1,0>:d     r24.0<0;1,0>:d  
(W)     add (1|M0)               r2.1<1>:d     r2.7<0;1,0>:d     r23.0<0;1,0>:d  
(W)     add (1|M0)               r2.0<1>:d     r2.7<0;1,0>:d     r22.0<0;1,0>:d   {Compacted}
(W)     shl (1|M0)               r7.7<1>:d     r20.2<0;1,0>:d    2:w               {F@7}
(W)     shl (1|M0)               r7.0<1>:d     r20.1<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r7.6<1>:d     r2.7<0;1,0>:d     r21.0<0;1,0>:d  
(W)     add (1|M0)               r7.5<1>:d     r2.7<0;1,0>:d     r20.0<0;1,0>:d  
(W)     add (1|M0)               r7.4<1>:d     r2.7<0;1,0>:d     r17.0<0;1,0>:d  
(W)     add (1|M0)               r7.3<1>:d     r2.7<0;1,0>:d     r16.0<0;1,0>:d  
(W)     add (1|M0)               r7.2<1>:d     r2.7<0;1,0>:d     r13.0<0;1,0>:d  
(W)     add (1|M0)               r7.1<1>:d     r2.7<0;1,0>:d     r110.0<0;1,0>:d 
        mad (8|M0)               r74.0<1>:f    r8.0<1;0>:f       acc2.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r32.0<1;0>:f      acc3.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r33.0<1;0>:f      acc0.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r64.0<1;0>:f      acc1.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r80.0<1;0>:f      r49.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r54.0<1>:f    r81.0<1;0>:f      r48.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r82.0<1;0>:f      r41.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r83.0<1;0>:f      r40.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r84.0<1;0>:f      r37.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r73.0<1;0>:f      r36.0<1;0>:f      r46.0<1>:f       {Compacted,F@7}
(W)     shl (1|M0)               r17.5<1>:d    r17.7<0;1,0>:d    2:w              
(W)     add (1|M0)               r8.1<1>:d     r2.7<0;1,0>:d     r31.0<0;1,0>:d   {F@7}
(W)     add (1|M0)               r8.2<1>:d     r2.7<0;1,0>:d     r30.0<0;1,0>:d  
(W)     add (1|M0)               r8.3<1>:d     r2.7<0;1,0>:d     r29.0<0;1,0>:d  
(W)     add (1|M0)               r8.4<1>:d     r2.7<0;1,0>:d     r28.0<0;1,0>:d  
(W)     shl (1|M0)               r17.6<1>:d    r2.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r20.2<1>:d    r2.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r20.1<1>:d    r2.5<0;1,0>:d     2:w              
(W)     add (1|M0)               r7.0<1>:d     r7.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r37.0<1>:d    r13.1<0;1,0>:d    r5.7<0;1,0>:d    {F@2}
(W)     add (1|M0)               r36.0<1>:d    r20.4<0;1,0>:d    r5.7<0;1,0>:d    {F@1}
(W)     add (1|M0)               r33.0<1>:d    r20.3<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r8.0<1>:d     r7.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r17.7<1>:d    r2.3<0;1,0>:d     2:w              
(W)     add (1|M0)               r32.0<1>:d    r17.5<0;1,0>:d    r5.7<0;1,0>:d   
(W)     shl (1|M0)               r20.6<1>:d    r8.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r20.5<1>:d    r8.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r2.7<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r7.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r2.6<1>:d     r7.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r2.5<1>:d     r7.5<0;1,0>:d     2:w              
(W)     shl (1|M0)               r20.4<1>:d    r8.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r20.3<1>:d    r8.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r2.3<1>:d     r7.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r17.5<1>:d    r2.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r2.0<1>:d     r7.1<0;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r7.2<0;1,0>:d     2:w              
(W)     send.ugm (1|M0)          r68      r7      null:0  a0.0        0x2210C500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r77      r37     null:0  a0.0        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r36     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r33     null:0  a0.0        0x2210C500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r8      null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r32     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r41.0<1>:d    r17.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r48.0<1>:d    r20.2<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r45.0<1>:d    r20.1<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r44.0<1>:d    r17.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r56.0<1>:d    r20.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r53.0<1>:d    r20.5<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r52.0<1>:d    r20.4<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r49.0<1>:d    r20.3<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r40.0<1>:d    r17.5<0;1,0>:d    r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:d     r2.1<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r37.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d    {$8.src}
(W)     add (1|M0)               r36.0<1>:d    r2.6<0;1,0>:d     r5.7<0;1,0>:d    {$9.src}
(W)     add (1|M0)               r33.0<1>:d    r2.5<0;1,0>:d     r5.7<0;1,0>:d    {$10.src}
(W)     add (1|M0)               r8.0<1>:d     r2.2<0;1,0>:d     r5.7<0;1,0>:d    {$11.src}
(W)     add (1|M0)               r32.0<1>:d    r2.3<0;1,0>:d     r5.7<0;1,0>:d    {$12.src}
(W)     send.ugm (1|M0)          r57      r48     null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r56     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r53     null:0  a0.0        0x2210C500           {ExBSO,A@7,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r61      r52     null:0  a0.0        0x2210C500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r49     null:0  a0.0        0x2210C500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.ugm (1|M0)          r48      r37     null:0  a0.0        0x2210C500           {ExBSO,A@5,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.ugm (1|M0)          r56      r45     null:0  a0.0        0x2210C500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r53      r44     null:0  a0.0        0x2210C500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r52      r41     null:0  a0.0        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.ugm (1|M0)          r49      r40     null:0  a0.0        0x2210C500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r37      r7      null:0  a0.0        0x2210C500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.ugm (1|M0)          r45      r36     null:0  a0.0        0x2210C500           {ExBSO,A@4,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r44      r33     null:0  a0.0        0x2210C500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r41      r32     null:0  a0.0        0x2210C500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r40      r8      null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r36      r2      null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shr (8|M0)               r7.0<1>:ud    r18.0<1;1,0>:ud   4:w               {$7.src}
        and (8|M0)               r32.0<1>:d    r9.0<1;1,0>:d     808464432:d               {$10.src}
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r7.0<1;0>:ud      r13.7<0;0>:ud     r32.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)               r81.0<1>:d    r10.0<1;1,0>:d    808464432:d              
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1616928864:d               {I@2}
        shr (8|M0)               r8.0<1>:ud    r9.0<1;1,0>:ud    2:w               {$11.src}
        sync.nop                             null                             {Compacted,$12.src}
        xor (8|M0)               r2.0<2>:b     r32.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r9.0<2>:b     r32.1<4;1,0>:b    -128:w              
        mov (8|M0)               r18.0<4>:ub   r2.0<2;1,0>:ub                   {I@2}
        shr (8|M0)               r80.0<1>:ud   r10.0<1;1,0>:ud   2:w              
        shr (8|M0)               r7.0<1>:ud    r14.0<1;1,0>:ud   4:w              
        bfn.0xF8 (8|M0)          r81.0<1>:ud   r19.0<1;0>:ud     r13.7<0;0>:ud     r81.0<1>:ud      // s0&s1|s2
        xor (8|M0)               r14.0<2>:b    r32.2<4;1,0>:b    -128:w              
        mov (8|M0)               r19.0<1>:f    r18.0<4;1,0>:b                   {A@2}
        mov (8|M0)               r18.0<4>:ub   r9.0<2;1,0>:ub                   {F@1}
        and (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    808464432:d              
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r77.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r76.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r73.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc1.0<1>:f   r16.1<0;0>:f      r63.0<1;0>:f      r72.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r86.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r69.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r85.0<1>:f    r16.1<0;0>:f      r63.0<1;0>:f      r68.0<0>:f       {Compacted,$7.dst}
        add (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r14.0<4>:ub   r14.0<2;1,0>:ub                  {I@4}
        shr (8|M0)               r63.0<1>:ud   r15.0<1;1,0>:ud   4:w               {F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r77.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r76.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r72.1<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r86.0<1;0>:f      r62.0<1;0>:f      r69.1<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r85.0<1;0>:f      r62.0<1;0>:f      r68.1<0>:f       {Compacted}
        xor (8|M0)               r10.0<2>:b    r32.3<4;1,0>:b    -128:w              
        mov (8|M0)               r62.0<1>:f    r18.0<4;1,0>:b                   {I@6}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     808464432:d              
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r33.0<1>:d    r81.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r14.0<1>:f    r14.0<4;1,0>:b                   {I@5}
        bfn.0xF8 (8|M0)          r80.0<1>:ud   r63.0<1;0>:ud     r13.7<0;0>:ud     r80.0<1>:ud      {I@4} // s0&s1|s2
        xor (8|M0)               r18.0<2>:b    r81.0<4;1,0>:b    -128:w               {F@2}
        mov (8|M0)               r10.0<4>:ub   r10.0<2;1,0>:ub                  {I@5}
        mad (8|M0)               r63.0<1>:f    acc2.0<1;0>:f     r59.0<1;0>:f      r77.2<0>:f       {Compacted,I@3}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r59.0<1;0>:f      r76.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r73.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r59.0<1;0>:f      r72.2<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r59.0<1;0>:f      r69.2<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r104.0<1;0>:f     r59.0<1;0>:f      r68.2<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r7.0<1;0>:ud      r13.7<0;0>:ud     r8.0<1>:ud       // s0&s1|s2
        add (8|M0)               r80.0<1>:d    r80.0<1;1,0>:d    1616928864:d              
        add (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     1616928864:d               {I@2}
        mov (8|M0)               r8.0<1>:d     r80.0<1;1,0>:d                   {I@2}
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r19.0<1;0>:f      r65.0<0>:f       {Compacted,$14.dst}
        xor (8|M0)               r32.0<2>:b    r33.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r65.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r58.0<1;0>:f      r77.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r75.0<1>:f    acc3.0<1;0>:f     r58.0<1;0>:f      r76.3<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r73.3<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    acc1.0<1;0>:f     r58.0<1;0>:f      r72.3<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r58.0<1;0>:f      r69.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r83.0<1>:f    r84.0<1;0>:f      r58.0<1;0>:f      r68.3<0>:f       {Compacted,F@7}
        xor (8|M0)               r58.0<2>:b    r33.1<4;1,0>:b    -128:w               {F@1}
        mad (8|M0)               r59.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r65.2<0>:f       {Compacted}
(W)     or (1|M0)                r2.5<1>:d     r13.3<0;1,0>:d    96:w              
        xor (8|M0)               r2.0<2>:b     r7.0<4;1,0>:b     -128:w               {I@5}
        xor (8|M0)               r9.0<2>:b     r7.1<4;1,0>:b     -128:w              
        xor (8|M0)               r15.0<2>:b    r7.2<4;1,0>:b     -128:w              
(W)     add (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     r31.0<0;1,0>:d   {I@4}
(W)     add (1|M0)               r2.7<1>:d     r2.5<0;1,0>:d     r30.0<0;1,0>:d  
(W)     add (1|M0)               r9.4<1>:d     r2.5<0;1,0>:d     r25.0<0;1,0>:d  
(W)     add (1|M0)               r9.5<1>:d     r2.5<0;1,0>:d     r24.0<0;1,0>:d  
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r19.0<1;0>:f      r64.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      r19.0<1;0>:f      r61.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r16.1<0;0>:f      r19.0<1;0>:f      r60.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r19.0<1;0>:f      r57.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r99.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r56.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r98.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r53.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r97.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r52.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r96.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r49.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r90.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r48.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r89.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r45.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r88.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r44.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r87.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r41.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r86.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r40.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r85.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r37.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r19.0<1>:f    r16.1<0;0>:f      r19.0<1;0>:f      r36.0<0>:f       {Compacted,$12.dst}
(W)     add (1|M0)               r9.6<1>:d     r2.5<0;1,0>:d     r23.0<0;1,0>:d  
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r62.0<1;0>:f      r64.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r61.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:f      r60.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r62.0<1;0>:f      r57.1<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r99.0<1;0>:f      r62.0<1;0>:f      r56.1<0>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r98.0<1;0>:f      r62.0<1;0>:f      r53.1<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      r62.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      r62.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r62.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r62.0<1;0>:f      r45.1<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r62.0<1;0>:f      r44.1<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r62.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r62.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r62.0<1;0>:f      r37.1<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r19.0<1;0>:f      r62.0<1;0>:f      r36.1<0>:f       {Compacted}
        mov (8|M0)               r98.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r10.0<4>:ub   r18.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               r18.0<1>:f    acc3.0<1;0>:f     r14.0<1;0>:f      r64.2<0>:f       {Compacted,I@1}
        mad (8|M0)               r81.0<1>:f    acc0.0<1;0>:f     r14.0<1;0>:f      r61.2<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc1.0<1;0>:f     r14.0<1;0>:f      r60.2<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r57.2<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r94.0<1;0>:f      r14.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r95.0<1;0>:f      r14.0<1;0>:f      r53.2<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r97.0<1;0>:f      r14.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r96.0<1;0>:f      r14.0<1;0>:f      r49.2<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r14.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r14.0<1;0>:f      r45.2<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r14.0<1;0>:f      r44.2<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r14.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r14.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r14.0<1;0>:f      r37.2<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r62.0<1;0>:f      r14.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r98.0<1;0>:f      r65.3<0>:f       {Compacted}
        xor (8|M0)               r14.0<2>:b    r80.0<4;1,0>:b    -128:w               {F@2}
        xor (8|M0)               r62.0<2>:b    r33.2<4;1,0>:b    -128:w              
        mad (8|M0)               r80.0<1>:f    r63.0<1;0>:f      r122.0<1;0>:f     r77.4<0>:f       {Compacted,I@2}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r122.0<1;0>:f     r76.4<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r122.0<1;0>:f     r73.4<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r122.0<1;0>:f     r72.4<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r122.0<1;0>:f     r69.4<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r122.0<1;0>:f     r68.4<0>:f       {Compacted}
        mov (8|M0)               r63.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r10.0<4>:ub   r58.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r98.0<1;0>:f      r64.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r81.0<1;0>:f      r98.0<1;0>:f      r61.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r84.0<1;0>:f      r98.0<1;0>:f      r60.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r91.0<1;0>:f      r98.0<1;0>:f      r57.3<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r92.0<1;0>:f      r98.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r93.0<1;0>:f      r98.0<1;0>:f      r53.3<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r94.0<1;0>:f      r98.0<1;0>:f      r52.3<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r98.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r98.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r98.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r98.0<1;0>:f      r44.3<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r98.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r98.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r98.0<1;0>:f      r37.3<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r98.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r80.0<1;0>:f      r123.0<1;0>:f     r77.5<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r123.0<1;0>:f     r76.5<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r82.0<1;0>:f      r123.0<1;0>:f     r73.5<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r123.0<1;0>:f     r72.5<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r123.0<1;0>:f     r69.5<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r83.0<1;0>:f      r123.0<1;0>:f     r68.5<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r59.0<1;0>:f      r63.0<1;0>:f      r65.4<0>:f       {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r64.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r63.0<1;0>:f      r61.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r63.0<1;0>:f      r60.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r63.0<1;0>:f      r57.4<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r103.0<1;0>:f     r63.0<1;0>:f      r56.4<0>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r104.0<1;0>:f     r63.0<1;0>:f      r53.4<0>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r105.0<1;0>:f     r63.0<1;0>:f      r52.4<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     r63.0<1;0>:f      r49.4<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r90.0<1;0>:f      r63.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r89.0<1;0>:f      r63.0<1;0>:f      r45.4<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r88.0<1;0>:f      r63.0<1;0>:f      r44.4<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r87.0<1;0>:f      r63.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r63.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r63.0<1;0>:f      r37.4<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     r63.0<1;0>:f      r36.4<0>:f       {Compacted}
        mov (8|M0)               r59.0<1>:f    r10.0<4;1,0>:b                   {I@1}
        mov (8|M0)               r10.0<4>:ub   r62.0<2;1,0>:ub                  {F@1}
        shr (8|M0)               r63.0<1>:ud   r12.0<1;1,0>:ud   r13.4<0;1,0>:d  
        mad (8|M0)               r62.0<1>:f    r80.0<1;0>:f      r126.0<1;0>:f     r77.6<0>:f       {Compacted,I@2}
        mad (8|M0)               r75.0<1>:f    r75.0<1;0>:f      r126.0<1;0>:f     r76.6<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r82.0<1;0>:f      r126.0<1;0>:f     r73.6<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r79.0<1;0>:f      r126.0<1;0>:f     r72.6<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r78.0<1;0>:f      r126.0<1;0>:f     r69.6<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r83.0<1;0>:f      r126.0<1;0>:f     r68.6<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r59.0<1;0>:f      r65.5<0>:f       {Compacted}
        mov (8|M0)               r83.0<1>:f    r10.0<4;1,0>:b                  
        mov (8|M0)               r10.0<4>:ub   r32.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               r32.0<1>:f    acc3.0<1;0>:f     r59.0<1;0>:f      r64.5<0>:f       {Compacted,I@1}
        mad (8|M0)               r88.0<1>:f    acc0.0<1;0>:f     r59.0<1;0>:f      r61.5<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    acc1.0<1;0>:f     r59.0<1;0>:f      r60.5<0>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    acc2.0<1;0>:f     r59.0<1;0>:f      r57.5<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r98.0<1;0>:f      r59.0<1;0>:f      r56.5<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r99.0<1;0>:f      r59.0<1;0>:f      r53.5<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r102.0<1;0>:f     r59.0<1;0>:f      r52.5<0>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r100.0<1;0>:f     r59.0<1;0>:f      r49.5<0>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r103.0<1;0>:f     r59.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r104.0<1;0>:f     r59.0<1;0>:f      r45.5<0>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r105.0<1;0>:f     r59.0<1;0>:f      r44.5<0>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r106.0<1;0>:f     r59.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r86.0<1;0>:f      r59.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r85.0<1;0>:f      r59.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r101.0<1;0>:f     r59.0<1;0>:f      r36.5<0>:f       {Compacted}
(W)     add (1|M0)               r9.7<1>:d     r2.5<0;1,0>:d     r22.0<0;1,0>:d  
(W)     add (1|M0)               r15.5<1>:d    r2.5<0;1,0>:d     r13.0<0;1,0>:d  
(W)     add (1|M0)               r15.4<1>:d    r2.5<0;1,0>:d     r110.0<0;1,0>:d 
        xor (8|M0)               r19.0<2>:b    r7.3<4;1,0>:b     -128:w              
(W)     add (1|M0)               r14.4<1>:d    r2.5<0;1,0>:d     r21.0<0;1,0>:d  
(W)     add (1|M0)               r14.5<1>:d    r2.5<0;1,0>:d     r20.0<0;1,0>:d  
(W)     add (1|M0)               r14.6<1>:d    r2.5<0;1,0>:d     r17.0<0;1,0>:d  
(W)     add (1|M0)               r14.7<1>:d    r2.5<0;1,0>:d     r16.0<0;1,0>:d  
        xor (8|M0)               r18.0<2>:b    r8.1<4;1,0>:b     -128:w              
        xor (8|M0)               r58.0<2>:b    r8.2<4;1,0>:b     -128:w              
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r83.0<1;0>:f      r65.6<0>:f       {Compacted}
        mov (8|M0)               r10.0<1>:f    r10.0<4;1,0>:b                  
        xor (8|M0)               r7.0<2>:b     r8.3<4;1,0>:b     -128:w              
(W)     add (1|M0)               r7.4<1>:d     r2.5<0;1,0>:d     r29.0<0;1,0>:d  
(W)     add (1|M0)               r7.5<1>:d     r2.5<0;1,0>:d     r28.0<0;1,0>:d  
(W)     add (1|M0)               r7.6<1>:d     r2.5<0;1,0>:d     r27.0<0;1,0>:d  
(W)     add (1|M0)               r7.7<1>:d     r2.5<0;1,0>:d     r26.0<0;1,0>:d  
        mad (8|M0)               acc3.0<1>:f   r62.0<1;0>:f      r66.0<1;0>:f      r77.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r75.0<1;0>:f      r66.0<1;0>:f      r76.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r80.0<1;0>:f      r66.0<1;0>:f      r73.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r79.0<1;0>:f      r66.0<1;0>:f      r72.7<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r78.0<1;0>:f      r66.0<1;0>:f      r69.7<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r82.0<1;0>:f      r66.0<1;0>:f      r68.7<0>:f       {Compacted}
        mov (8|M0)               r62.0<1>:f    r63.0<4;1,0>:b                  
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r83.0<1;0>:f      r64.6<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r88.0<1;0>:f      r83.0<1;0>:f      r61.6<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r89.0<1;0>:f      r83.0<1;0>:f      r60.6<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r90.0<1;0>:f      r83.0<1;0>:f      r57.6<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r91.0<1;0>:f      r83.0<1;0>:f      r56.6<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r92.0<1;0>:f      r83.0<1;0>:f      r53.6<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r93.0<1;0>:f      r83.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r94.0<1;0>:f      r83.0<1;0>:f      r49.6<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r95.0<1;0>:f      r83.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r96.0<1;0>:f      r83.0<1;0>:f      r45.6<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r97.0<1;0>:f      r83.0<1;0>:f      r44.6<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r98.0<1;0>:f      r83.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    r99.0<1;0>:f      r83.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r100.0<1;0>:f     r83.0<1;0>:f      r37.6<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r59.0<1;0>:f      r83.0<1;0>:f      r36.6<0>:f       {Compacted}
(W)     shl (1|M0)               r17.5<1>:d    r9.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r15.7<1>:d    r9.5<0;1,0>:d     2:w              
(W)     shl (1|M0)               r15.6<1>:d    r9.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r18.7<1>:d    r2.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r18.6<1>:d    r2.7<0;1,0>:d     2:w              
(W)     shl (1|M0)               r18.5<1>:d    r7.4<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r18.4<1>:d    r7.5<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r17.7<1>:d    r7.6<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.5<1>:d     r15.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r17.6<1>:d    r7.7<0;1,0>:d     2:w               {I@7}
        mad (8|M0)               r3.0<1>:f     r3.0<1;0>:f       acc3.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r34.0<1;0>:f      acc0.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r35.0<1;0>:f      acc1.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r38.0<1;0>:f      acc2.0<1;0>:f     r46.0<1>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r39.0<1;0>:f      r69.0<1;0>:f      r46.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r42.0<1;0>:f      r68.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r62.0<1>:f    r109.0<1;1,0>:f   r62.0<1;1,0>:f   {Compacted}
(W)     shl (1|M0)               r2.6<1>:d     r15.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r2.7<1>:d     r14.7<0;1,0>:d    2:w              
(W)     shl (1|M0)               r7.4<1>:d     r14.6<0;1,0>:d    2:w              
(W)     shl (1|M0)               r7.5<1>:d     r14.5<0;1,0>:d    2:w              
(W)     shl (1|M0)               r7.6<1>:d     r14.4<0;1,0>:d    2:w              
(W)     shl (1|M0)               r7.7<1>:d     r9.7<0;1,0>:d     2:w              
        mad (8|M0)               acc3.0<1>:f   r33.0<1;0>:f      r10.0<1;0>:f      r65.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r32.0<1;0>:f      r10.0<1;0>:f      r64.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r63.0<1;0>:f      r10.0<1;0>:f      r61.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r66.0<1;0>:f      r10.0<1;0>:f      r60.7<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r76.0<1;0>:f      r10.0<1;0>:f      r57.7<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r77.0<1;0>:f      r10.0<1;0>:f      r56.7<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r78.0<1;0>:f      r10.0<1;0>:f      r53.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r79.0<1;0>:f      r10.0<1;0>:f      r52.7<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r88.0<1;0>:f      r10.0<1;0>:f      r49.7<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r87.0<1;0>:f      r10.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r86.0<1;0>:f      r10.0<1;0>:f      r45.7<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r85.0<1;0>:f      r10.0<1;0>:f      r44.7<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r84.0<1;0>:f      r10.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r82.0<1;0>:f      r10.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r80.0<1;0>:f      r10.0<1;0>:f      r37.7<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r83.0<1;0>:f      r10.0<1;0>:f      r36.7<0>:f       {Compacted}
(W)     add (1|M0)               r61.0<1>:d    r18.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r60.0<1>:d    r18.6<0;1,0>:d    r5.7<0;1,0>:d   
        mad (8|M0)               r44.0<1>:f    r74.0<1;0>:f      acc3.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r71.0<1;0>:f      acc0.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r70.0<1;0>:f      acc1.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r67.0<1;0>:f      acc2.0<1;0>:f     r62.0<1>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r55.0<1;0>:f      r68.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r54.0<1;0>:f      r65.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r51.0<1;0>:f      r64.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r50.0<1;0>:f      r57.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r47.0<1;0>:f      r56.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r43.0<1;0>:f      r53.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r3.0<1;0>:f       r33.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r8.0<1;0>:f       r32.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r59.0<1;0>:f      r52.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r72.0<1;0>:f      r49.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r69.0<1;0>:f      r48.0<1;0>:f      r62.0<1>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r46.0<1;0>:f      r45.0<1;0>:f      r62.0<1>:f       {Compacted}
(W)     add (1|M0)               r59.0<1>:d    r18.5<0;1,0>:d    r5.7<0;1,0>:d    {F@4}
(W)     add (1|M0)               r57.0<1>:d    r18.4<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r56.0<1>:d    r17.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r55.0<1>:d    r17.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r54.0<1>:d    r17.5<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r53.0<1>:d    r15.7<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r52.0<1>:d    r15.6<0;1,0>:d    r5.7<0;1,0>:d   
(W)     add (1|M0)               r51.0<1>:d    r7.7<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r50.0<1>:d    r7.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r49.0<1>:d    r7.5<0;1,0>:d     r5.7<0;1,0>:d    {F@3}
(W)     add (1|M0)               r48.0<1>:d    r7.4<0;1,0>:d     r5.7<0;1,0>:d    {F@2}
(W)     add (1|M0)               r47.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r45.0<1>:d    r2.6<0;1,0>:d     r5.7<0;1,0>:d    {F@1}
(W)     add (1|M0)               r46.0<1>:d    r2.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     send.ugm (1|M0)          r76      r61     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r60     null:0  a0.0        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r59     null:0  a0.0        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r69      r57     null:0  a0.0        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r56     null:0  a0.0        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r55     null:0  a0.0        0x2210C500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r54     null:0  a0.0        0x2210C500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.ugm (1|M0)          r61      r53     null:0  a0.0        0x2210C500           {ExBSO,A@7,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r60      r52     null:0  a0.0        0x2210C500           {ExBSO,A@7,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.ugm (1|M0)          r57      r51     null:0  a0.0        0x2210C500           {ExBSO,A@7,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r56      r50     null:0  a0.0        0x2210C500           {ExBSO,A@6,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r53      r49     null:0  a0.0        0x2210C500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r52      r48     null:0  a0.0        0x2210C500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.ugm (1|M0)          r49      r47     null:0  a0.0        0x2210C500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r48      r45     null:0  a0.0        0x2210C500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r45      r46     null:0  a0.0        0x2210C500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        mov (8|M0)               r46.0<4>:ub   r2.0<2;1,0>:ub                   {$13.src}
        mov (8|M0)               r9.0<4>:ub    r9.0<2;1,0>:ub                  
        mov (8|M0)               r46.0<1>:f    r46.0<4;1,0>:b                   {I@2}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r47.0<1>:f    r9.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r9.0<4>:ub    r15.0<2;1,0>:ub                  {F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r13.6<0;1,0>:ud   0x3:uw             
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r46.0<1;0>:f      r76.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r91.0<1>:f    acc3.0<1;0>:f     r47.0<1;0>:f      r76.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      r46.0<1;0>:f      r73.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   r16.1<0;0>:f      r46.0<1;0>:f      r72.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   r16.1<0;0>:f      r46.0<1;0>:f      r69.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      r46.0<1;0>:f      r68.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r66.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r65.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r67.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r64.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r70.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r61.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r71.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r60.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r74.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r57.0<0>:f       {Compacted,$7.dst}
        mad (8|M0)               r84.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r56.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r85.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r53.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r86.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r52.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r87.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r49.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r89.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r48.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r88.0<1>:f    r16.1<0;0>:f      r46.0<1;0>:f      r45.0<0>:f       {Compacted,$13.dst}
        mov (8|M0)               r46.0<1>:f    r9.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r9.0<4>:ub    r19.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r47.0<1;0>:f      r72.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r47.0<1;0>:f      r69.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r47.0<1;0>:f      r68.1<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r66.0<1;0>:f      r47.0<1;0>:f      r65.1<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r47.0<1;0>:f      r64.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r70.0<1;0>:f      r47.0<1;0>:f      r61.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r71.0<1;0>:f      r47.0<1;0>:f      r60.1<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r74.0<1;0>:f      r47.0<1;0>:f      r57.1<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r84.0<1;0>:f      r47.0<1;0>:f      r56.1<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r85.0<1;0>:f      r47.0<1;0>:f      r53.1<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r86.0<1;0>:f      r47.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r87.0<1;0>:f      r47.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r89.0<1;0>:f      r47.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r88.0<1;0>:f      r47.0<1;0>:f      r45.1<0>:f       {Compacted,I@1}
        mad (8|M0)               r89.0<1>:f    r91.0<1;0>:f      r46.0<1;0>:f      r76.2<0>:f       {Compacted}
        mov (8|M0)               r15.0<1>:f    r9.0<4;1,0>:b                   
        mad (8|M0)               r88.0<1>:f    acc0.0<1;0>:f     r46.0<1;0>:f      r73.2<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    acc1.0<1;0>:f     r46.0<1;0>:f      r72.2<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    acc2.0<1;0>:f     r46.0<1;0>:f      r69.2<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    acc3.0<1;0>:f     r46.0<1;0>:f      r68.2<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r80.0<1;0>:f      r46.0<1;0>:f      r65.2<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r46.0<1;0>:f      r64.2<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r46.0<1;0>:f      r61.2<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r46.0<1;0>:f      r60.2<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r46.0<1;0>:f      r57.2<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r46.0<1;0>:f      r56.2<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r46.0<1;0>:f      r53.2<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r54.0<1;0>:f      r46.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r51.0<1;0>:f      r46.0<1;0>:f      r49.2<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r50.0<1;0>:f      r46.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r19.0<1;0>:f      r46.0<1;0>:f      r45.2<0>:f       {Compacted}
        mov (8|M0)               r9.0<4>:ub    r14.0<2;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   r89.0<1;0>:f      r15.0<1;0>:f      r76.3<0>:f       {Compacted}
        mov (8|M0)               r14.0<1>:f    r9.0<4;1,0>:b                    {I@1}
        mov (8|M0)               r9.0<4>:ub    r18.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               acc1.0<1>:f   r88.0<1;0>:f      r15.0<1;0>:f      r73.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r87.0<1;0>:f      r15.0<1;0>:f      r72.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r74.0<1;0>:f      r15.0<1;0>:f      r69.3<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r71.0<1;0>:f      r15.0<1;0>:f      r68.3<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r70.0<1;0>:f      r15.0<1;0>:f      r65.3<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r15.0<1;0>:f      r64.3<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r15.0<1;0>:f      r61.3<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r15.0<1;0>:f      r60.3<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r62.0<1;0>:f      r15.0<1;0>:f      r57.3<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r59.0<1;0>:f      r15.0<1;0>:f      r56.3<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r15.0<1;0>:f      r53.3<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r86.0<1;0>:f      r15.0<1;0>:f      r52.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r85.0<1;0>:f      r15.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r84.0<1;0>:f      r15.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r54.0<1;0>:f      r15.0<1;0>:f      r45.3<0>:f       {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r76.4<0>:f       {Compacted}
        mov (8|M0)               r15.0<1>:f    r9.0<4;1,0>:b                   
        mov (8|M0)               r9.0<4>:ub    r58.0<2;1,0>:ub                  {F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r73.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r72.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r69.4<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r71.0<1;0>:f      r14.0<1;0>:f      r68.4<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r70.0<1;0>:f      r14.0<1;0>:f      r65.4<0>:f       {Compacted,I@1}
        mad (8|M0)               r88.0<1>:f    r67.0<1;0>:f      r14.0<1;0>:f      r64.4<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r66.0<1;0>:f      r14.0<1;0>:f      r61.4<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r63.0<1;0>:f      r14.0<1;0>:f      r60.4<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r62.0<1;0>:f      r14.0<1;0>:f      r57.4<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r59.0<1;0>:f      r14.0<1;0>:f      r56.4<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r55.0<1;0>:f      r14.0<1;0>:f      r53.4<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r51.0<1;0>:f      r14.0<1;0>:f      r52.4<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r50.0<1;0>:f      r14.0<1;0>:f      r49.4<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r19.0<1;0>:f      r14.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r18.0<1;0>:f      r14.0<1;0>:f      r45.4<0>:f       {Compacted}
        shr (8|M0)               r18.0<1>:ud   r12.0<1;1,0>:ud   r2.4<0;1,0>:d    {F@1}
        mad (8|M0)               r80.0<1>:f    acc0.0<1;0>:f     r15.0<1;0>:f      r76.5<0>:f       {Compacted}
        mov (8|M0)               r14.0<1>:f    r9.0<4;1,0>:b                   
        mov (8|M0)               r2.0<4>:ub    r7.0<2;1,0>:ub                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r73.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r72.5<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r69.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r89.0<1;0>:f      r15.0<1;0>:f      r68.5<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      r15.0<1;0>:f      r65.5<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r88.0<1;0>:f      r15.0<1;0>:f      r64.5<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r15.0<1;0>:f      r61.5<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r87.0<1;0>:f      r15.0<1;0>:f      r60.5<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r86.0<1;0>:f      r15.0<1;0>:f      r57.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r15.0<1;0>:f      r56.5<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r66.0<1;0>:f      r15.0<1;0>:f      r53.5<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r85.0<1;0>:f      r15.0<1;0>:f      r52.5<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r63.0<1;0>:f      r15.0<1;0>:f      r49.5<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r84.0<1;0>:f      r15.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r74.0<1;0>:f      r15.0<1;0>:f      r45.5<0>:f       {Compacted,I@1}
        mov (8|M0)               r18.0<1>:f    r18.0<4;1,0>:b                  
        mad (8|M0)               r74.0<1>:f    r80.0<1;0>:f      r14.0<1;0>:f      r76.6<0>:f       {Compacted}
        mov (8|M0)               r2.0<1>:f     r2.0<4;1,0>:b                   
        mad (8|M0)               r71.0<1>:f    acc1.0<1;0>:f     r14.0<1;0>:f      r73.6<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    acc2.0<1;0>:f     r14.0<1;0>:f      r72.6<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    acc3.0<1;0>:f     r14.0<1;0>:f      r69.6<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    acc0.0<1;0>:f     r14.0<1;0>:f      r68.6<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r58.0<1;0>:f      r14.0<1;0>:f      r65.6<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r55.0<1;0>:f      r14.0<1;0>:f      r64.6<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r54.0<1;0>:f      r14.0<1;0>:f      r61.6<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r14.0<1;0>:f      r60.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r14.0<1;0>:f      r57.6<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r67.0<1;0>:f      r14.0<1;0>:f      r56.6<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r66.0<1;0>:f      r14.0<1;0>:f      r53.6<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r14.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r63.0<1;0>:f      r14.0<1;0>:f      r49.6<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r9.0<1;0>:f       r14.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r7.0<1;0>:f       r14.0<1;0>:f      r45.6<0>:f       {Compacted}
        mul (8|M0)               r18.0<1>:f    r109.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   r74.0<1;0>:f      r2.0<1;0>:f       r76.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r71.0<1;0>:f      r2.0<1;0>:f       r73.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r70.0<1;0>:f      r2.0<1;0>:f       r72.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r2.0<1;0>:f       r69.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r59.0<1;0>:f      r2.0<1;0>:f       r68.7<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r58.0<1;0>:f      r2.0<1;0>:f       r65.7<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r55.0<1;0>:f      r2.0<1;0>:f       r64.7<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r54.0<1;0>:f      r2.0<1;0>:f       r61.7<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r51.0<1;0>:f      r2.0<1;0>:f       r60.7<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r50.0<1;0>:f      r2.0<1;0>:f       r57.7<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r47.0<1;0>:f      r2.0<1;0>:f       r56.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r46.0<1;0>:f      r2.0<1;0>:f       r53.7<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r19.0<1;0>:f      r2.0<1;0>:f       r52.7<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r15.0<1;0>:f      r2.0<1;0>:f       r49.7<0>:f       {Compacted}
        mad (8|M0)               r52.0<1>:f    r9.0<1;0>:f       r2.0<1;0>:f       r48.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r7.0<1;0>:f       r2.0<1;0>:f       r45.7<0>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r44.0<1;0>:f      acc1.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r94.0<1>:f    r42.0<1;0>:f      acc2.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r95.0<1>:f    r41.0<1;0>:f      acc3.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r96.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r18.0<1>:f       {Compacted}
        mad (8|M0)               r97.0<1>:f    r39.0<1;0>:f      r72.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r38.0<1;0>:f      r69.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    r37.0<1;0>:f      r68.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   r36.0<1;0>:f      r65.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r35.0<1;0>:f      r64.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r102.0<1>:f   r34.0<1;0>:f      r61.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   r33.0<1;0>:f      r60.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r104.0<1>:f   r32.0<1;0>:f      r57.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   r10.0<1;0>:f      r56.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r8.0<1;0>:f       r53.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r3.0<1;0>:f       r52.0<1;0>:f      r18.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r43.0<1;0>:f      r9.0<1;0>:f       r18.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L13576                  L13576                
L13544:
(W)     add (1|M0)               r13.6<1>:d    r13.6<0;1,0>:d    1:w              
(W)     jmpi                                 L2024                                
L13576:
        join (8|M0)                          L13656                                
L13592:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r16.2<0;1,0>:d    0:w              
(~f1.1) goto (8|M0)                          L13656                  L13656                
L13624:
(W)     add (1|M0)               r16.2<1>:d    r16.2<0;1,0>:d    1:w              
(W)     jmpi                                 L1840                                
L13656:
        join (8|M0)                          L24480                                
L13672:
(W)     shl (1|M0)               r5.0<1>:d     r17.3<0;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted,F@3}
        add (8|M0)               r2.0<1>:d     r5.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
        send.slm (8|M0)          null     r2      r91:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       512:w               {$14.src}
        send.slm (8|M0)          null     r2      r94:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       1024:w               {$15.src}
        send.slm (8|M0)          null     r2      r95:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       1536:w               {$0.src}
        send.slm (8|M0)          null     r2      r96:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       2048:w               {$1.src}
        send.slm (8|M0)          null     r2      r97:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       2560:w               {$2.src}
        send.slm (8|M0)          null     r2      r98:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       3072:w               {$3.src}
        send.slm (8|M0)          null     r2      r99:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       3584:w               {$4.src}
        send.slm (8|M0)          null     r2      r100:1  0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       4096:w               {$5.src}
        send.slm (8|M0)          null     r2      r101:1  0x0            0x02000504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       4608:w               {$6.src}
        send.slm (8|M0)          null     r2      r102:1  0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       5120:w               {$7.src}
        send.slm (8|M0)          null     r2      r103:1  0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       5632:w               {$8.src}
        send.slm (8|M0)          null     r2      r104:1  0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       6144:w               {$9.src}
        send.slm (8|M0)          null     r2      r105:1  0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       6656:w               {$10.src}
        send.slm (8|M0)          null     r2      r106:1  0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       7168:w               {$11.src}
        send.slm (8|M0)          null     r2      r107:1  0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r2.0<1>:d     r5.0<0;0>:d       r8.0<1;0>:d       7680:w               {$12.src}
        send.slm (8|M0)          null     r2      r108:1  0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.src}
(W)     send.slm (1|M0)          r2       r4      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r4.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r5.0<1>:d     24:w                              
(W)     shl (1|M0)               r5.3<1>:d     r5.5<0;1,0>:d     3:w              
(W)     bfn.0xF8 (1|M0)          r5.0<1>:ud    r8.0<0;0>:ud      r5.0<0;0>:ud      r17.4<0>:ud      {I@2} // s0&s1|s2
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     r5.5<0;1,0>:d   
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r2.0<1>:ud    r5.1<0;1,0>:ud                   {I@2}
(W)     add (1|M0)               r16.0<1>:d    r5.1<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mad (1|M0)               r6.0<1>:d     r5.1<0;0>:d       r5.5<0;0>:d       12:w              
(W)     shl (1|M0)               r17.0<1>:d    r5.2<0;1,0>:d     2:w               {Compacted,I@4}
(W)     send.ugm (1|M0)          r12      r2      null:0  a0.0        0x2210C500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r3       r16     null:0  a0.0        0x2210C500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r17     null:0  a0.0        0x2210C500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r2       r6      null:0  a0.0        0x2210C500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shr (8|M0)               r20.0<1>:ud   r8.0<1;1,0>:ud    5:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r20.0<1;1,0>:ud   r17.2<0;1,0>:ud  {I@1}
(~f1.0) goto (8|M0)                          L24480                  L24480                
L14576:
        add (8|M0)               r30.0<1>:d    r16.3<0;1,0>:d    r20.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r7.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r20.0<1;1,0>:d    9:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$3.src}
        add (8|M0)               r10.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.1<0;1,0>:d     2:w               {Compacted,I@5}
        and (8|M0)               r13.0<1>:d    r7.0<1;1,0>:d     124:w               {Compacted,I@5}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r6.0<1>:d     r10.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.2        0x2210C500           {ExBSO,A@5,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        shl (8|M0)               r15.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.1<0;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r6.0<1>:d     r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r14.0<1>:d    r18.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        send.ugm (8|M0)          r7       r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          r27      r14     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    128:w               {Compacted,$5.src}
(W)     send.ugm (1|M0)          r33      r16     null:0  a0.2        0x2210C500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r26      r15     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    256:w               {Compacted,$8.src}
(W)     mov (1|M0)               r5.2<1>:f     0xBF317200:f                              
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r23      r15     null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    384:w               {Compacted,$9.src}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
(W)     shl (1|M0)               r16.0<1>:d    r5.1<0;1,0>:d     2:w               {Compacted,$7.src}
        rndz (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r21.0<1;0>:f      r5.2<0>:f        {Compacted,F@2}
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
(W)     shl (1|M0)               r6.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted,I@1}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r5.1<1>:f     0xB5BFBE8E:f                               {I@1}
        rndz (8|M0)              r29.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r5.1<0>:f        {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r5.2<0>:f        {Compacted}
(W)     send.ugm (1|M0)          r35      r16     null:0  a0.2        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r29.0<1;0>:f      r5.2<0>:f        {Compacted,F@6}
(W)     send.ugm (1|M0)          r34      r6      null:0  a0.2        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r19.0<1>:f    r21.0<1;1,0>:f                   {$13}
        rndz (8|M0)              r25.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r31.0<1>:f    r14.0<1;1,0>:f                   {@4,$14}
        mul (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r18.0<1>:f    r28.0<1;1,0>:f                   {$15}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        mad (8|M0)               acc1.0<1>:f   -r22.0<1;0>:f     r25.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r24.0<1;1,0>:f                   {@5,$6}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r24.0<1>:f    r15.0<1;1,0>:f                   {@5,$8}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r29.0<1;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r19.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(~f1.0) sel (8|M0)               r26.0<1>:f    r19.0<1;1,0>:f    inf:f               {F@5}
(f0.1)  mov (8|M0)               r18.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r15.0<1>:f    r25.0<1;1,0>:f                   {$10}
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@7,$13}
        sync.nop                             null                             {Compacted,$10.src}
(~f1.1) sel (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.1   r18.0<1>:d    r26.0<1;1,0>:d    2139095040:d               {F@3}
(~f1.0) sel (8|M0)               r24.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r25.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r5.4<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$10.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
(f1.1)  sel (8|M0)               r21.0<1>:f    r5.4<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@2}
(f0.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r18.0<1;1,0>:d    0:w               {F@1}
(~f0.0) sel (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f0.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r5.6<1>:hf    0x1:hf                             
        and (8|M0)    (eq)f1.0   null<1>:d     r26.0<1;1,0>:d    8388607:d              
(f1.1)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r14.0<1;1,0>:d    0:w               {F@1}
(f0.1)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r19.0<1>:f    r5.4<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.1   r18.0<1>:d    r24.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.0)  sel (8|M0)               r28.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.7<1>:uw    f1.1<0;1,0>:uw                  
(f1.1)  sel (8|M0)               r36.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r25.0<1;1,0>:d    8388607:d              
        and (8|M0)    (eq)f1.1   r27.0<1>:d    r23.0<1;1,0>:d    2139095040:d              
(f0.0)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.0)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.12<1>:uw   f1.1<0;1,0>:uw                  
        and (8|M0)    (eq)f1.0   null<1>:d     r24.0<1;1,0>:d    8388607:d              
(f0.1)  sel (8|M0)               r22.0<1>:f    r5.4<0;1,0>:f     1.0:f              
(f0.0)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f0.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r18.0<1;1,0>:d    0:w              
        or (8|M0)     (ne)f0.1   null<1>:uw    r29.0<1;1,0>:uw   r28.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   null<1>:d     r23.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r18.0<1>:f    r5.4<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f0.0<1>:uw    r5.7<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f0.0   null<1>:uw    r36.0<1;1,0>:uw   r31.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$4.dst}
(W)     mov (1|M0)               r5.13<1>:uw   f1.0<0;1,0>:uw                  
(f1.1)  sel (8|M0)               r32.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r27.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.7<1>:uw    f0.0<0;1,0>:uw                  
(W)     mov (1|M0)               f0.0<1>:uw    r5.13<0;1,0>:uw                  {I@4}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r27.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r5.14<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f1.1   null<1>:uw    r32.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@6}
(f0.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f0.0<1>:uw    r5.14<0;1,0>:uw                  {I@3}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {$14}
(f1.0)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$0.dst}
(f0.0)  mov (8|M0)               r18.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r31.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$7.dst}
(W)     not (1|M0)               f0.0<1>:uw    r5.7<0;1,0>:uw                   {F@2}
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$11.dst}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {$15}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f  {$14.dst}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r26.0<1;1,0>:f  
        mul (8|M0)               r8.0<1>:f     r24.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$2.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc3.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$0}
        mul (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$15.dst}
(f0.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@6,$2}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {I@2}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$3.dst}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r23.0<1;1,0>:f   {I@1}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@3}
(f1.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,F@2}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r30.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r7.0<1>:f     1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r10.0<1;1,0>:ud   r17.2<0;1,0>:ud  {I@3}
(W)     add (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r7:1    a0.0        0x2200B704           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L24480                  L24480                
L17104:
        add3 (8|M0)              r30.0<1>:d    r16.3<0;0>:d      r20.0<1;0>:d      4:w              
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.src}
        shl (8|M0)               r7.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r10.0<1;1,0>:d    9:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:d     r8.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r6.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.2        0x2210C500           {ExBSO,A@4,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        shl (8|M0)               r15.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r6.0<1>:d     r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r14.0<1>:d    r18.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        send.ugm (8|M0)          r7       r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          r27      r14     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    128:w               {Compacted,$6.src}
(W)     send.ugm (1|M0)          r33      r16     null:0  a0.2        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r26      r15     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    256:w               {Compacted,$9.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,$8.src}
        send.slm (8|M0)          r23      r15     null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    384:w               {Compacted,$10.src}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        rndz (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r21.0<1;0>:f      r5.2<0>:f        {Compacted,F@2}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$10.dst}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r5.1<0>:f        {Compacted}
        rndz (8|M0)              r29.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
(W)     send.ugm (1|M0)          r35      r16     null:0  a0.2        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r29.0<1;0>:f      r5.2<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r34      r6      null:0  a0.2        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r19.0<1>:f    r21.0<1;1,0>:f                   {$14}
        rndz (8|M0)              r25.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r31.0<1>:f    r14.0<1;1,0>:f                   {@4,$15}
        mul (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r18.0<1>:f    r28.0<1;1,0>:f                   {$0}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        mad (8|M0)               acc1.0<1>:f   -r22.0<1;0>:f     r25.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r24.0<1;1,0>:f                   {@5,$1}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r24.0<1>:f    r15.0<1;1,0>:f                   {@5,$2}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r29.0<1;1,0>:f                   {$3}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$0.dst}
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(f1.1)  mov (8|M0)               r19.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r15.0<1>:f    r25.0<1;1,0>:f                   {$4}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@5,$7}
(~f1.0) sel (8|M0)               r26.0<1>:f    r19.0<1;1,0>:f    inf:f               {F@4}
(f0.1)  mov (8|M0)               r18.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$4.src}
(~f1.1) sel (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    inf:f               {F@4}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$4.dst}
        and (8|M0)    (eq)f1.1   r18.0<1>:d    r26.0<1;1,0>:d    2139095040:d               {F@3}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
(~f1.0) sel (8|M0)               r24.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r25.0<1;1,0>:d    2139095040:d               {F@1}
        add (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f0.1   null<1>:d     r26.0<1;1,0>:d    8388607:d               {F@1}
(W)     mov (1|M0)               r5.6<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r5.12<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(~f0.0) sel (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@1}
(W)     mov (1|M0)               r5.4<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    0:w              
(f0.1)  sel (8|M0)               r28.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f0.1<1>:uw    r5.12<0;1,0>:uw                  {I@4}
(f1.1)  sel (8|M0)               r21.0<1>:f    r5.4<0;1,0>:f     1.0:f               {F@1}
(f0.0)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r14.0<1;1,0>:d    0:w               {Compacted,F@1}
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(f0.1)  sel (8|M0)               r19.0<1>:f    r5.4<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.0   r18.0<1>:d    r24.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r25.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r5.7<1>:uw    f0.0<0;1,0>:uw                  
(f0.0)  sel (8|M0)               r36.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.0   r27.0<1>:d    r23.0<1;1,0>:d    2139095040:d              
(f0.1)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f1.1)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.12<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.1   null<1>:d     r24.0<1;1,0>:d    8388607:d              
(f1.0)  sel (8|M0)               r22.0<1>:f    r5.4<0;1,0>:f     1.0:f              
(f0.1)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f0.1<1>:uw    r5.12<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r18.0<1;1,0>:d    0:w               {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r29.0<1;1,0>:uw   r28.0<1;1,0>:uw 
(f1.1)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.1   null<1>:d     r23.0<1;1,0>:d    8388607:d              
(f0.1)  sel (8|M0)               r18.0<1>:f    r5.4<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f0.1<1>:uw    r5.7<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r36.0<1;1,0>:uw   r31.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$5.dst}
(W)     mov (1|M0)               r5.13<1>:uw   f1.1<0;1,0>:uw                  
(f0.0)  sel (8|M0)               r32.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.0   null<1>:ud    r27.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.7<1>:uw    f0.1<0;1,0>:uw                  
(W)     mov (1|M0)               f0.1<1>:uw    r5.13<0;1,0>:uw                  {I@4}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r27.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r5.14<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.0   null<1>:uw    r32.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@6}
(f0.1)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f0.1<1>:uw    r5.14<0;1,0>:uw                  {I@3}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {$9}
(f1.1)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
(f0.1)  mov (8|M0)               r18.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.1   null<1>:uw    r31.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$8.dst}
(W)     not (1|M0)               f0.1<1>:uw    r5.7<0;1,0>:uw                   {F@2}
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$12.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {$10}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r26.0<1;1,0>:f  
        mul (8|M0)               r8.0<1>:f     r24.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc3.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$11}
        mul (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$10.dst}
(f1.0)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@6,$12}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {I@2}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc2.0<1;1,0>:f   r23.0<1;1,0>:f   {I@1}
(f0.1)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@3}
(f0.0)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,F@2}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d    8:w               {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r30.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f1.1)  mov (8|M0)               r7.0<1>:f     1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r10.0<1;1,0>:ud   r17.2<0;1,0>:ud  {I@3}
(W)     add (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r7:1    a0.0        0x2200B704           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L24480                  L24480                
L19568:
        add3 (8|M0)              r30.0<1>:d    r16.3<0;0>:d      r20.0<1;0>:d      8:w              
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
        shl (8|M0)               r7.0<1>:d     r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r18.0<1>:d    r10.0<1;1,0>:d    9:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r6.0<1>:d     r8.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,I@5}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@5}
(W)     mach (1|M0)              r6.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@6}
(W)     send.ugm (1|M0)          r32      r16     null:0  a0.2        0x2210C500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        shl (8|M0)               r15.0<1>:d    r30.0<1;1,0>:d    4:w               {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r6.0<1>:d     r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r14.0<1>:d    r18.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        send.ugm (8|M0)          r7       r15     null:0  a0.0        0x22403500           {ExBSO,A@5,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.slm (8|M0)          r27      r14     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    128:w               {Compacted,$15.src}
(W)     send.ugm (1|M0)          r33      r16     null:0  a0.2        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r26      r15     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    256:w               {Compacted,$2.src}
(W)     shl (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,$1.src}
        send.slm (8|M0)          r23      r15     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r15.0<1>:d    r14.0<1;1,0>:d    384:w               {Compacted,$3.src}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {$0.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r22      r15     null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        rndz (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r21.0<1;0>:f      r5.2<0>:f        {Compacted,F@2}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r21.0<1;0>:f      r5.1<0>:f        {Compacted}
        rndz (8|M0)              r29.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r26.0<1;0>:f     r28.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
(W)     send.ugm (1|M0)          r35      r16     null:0  a0.2        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r29.0<1;0>:f      r5.2<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r34      r6      null:0  a0.2        0x2210C500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r19.0<1>:f    r21.0<1;1,0>:f                   {$7}
        rndz (8|M0)              r25.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r31.0<1>:f    r14.0<1;1,0>:f                   {@4,$8}
        mul (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r29.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r18.0<1>:f    r28.0<1;1,0>:f                   {$9}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        mad (8|M0)               acc1.0<1>:f   -r22.0<1;0>:f     r25.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
        mul (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r28.0<1>:f    r24.0<1;1,0>:f                   {@5,$10}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r5.1<0>:f        {Compacted}
        math.exp (8|M0)          r24.0<1>:f    r15.0<1;1,0>:f                   {@4,$11}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r29.0<1;1,0>:f                   {$12}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r19.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r18.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r15.0<1>:f    r25.0<1;1,0>:f                   {$13}
(~f1.1) sel (8|M0)               r26.0<1>:f    r19.0<1;1,0>:f    inf:f               {F@7}
        math.exp (8|M0)          r21.0<1>:f    r21.0<1;1,0>:f                   {@6,$0}
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$13.src}
(~f0.1) sel (8|M0)               r25.0<1>:f    r18.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f0.1   r18.0<1>:d    r26.0<1;1,0>:d    2139095040:d               {A@3}
(~f0.0) sel (8|M0)               r24.0<1>:f    r14.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f0.0   r14.0<1>:d    r25.0<1;1,0>:d    2139095040:d               {F@1}
(W)     mov (1|M0)               r5.4<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$13.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
(f0.1)  sel (8|M0)               r21.0<1>:f    r5.4<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.12<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@2}
(f1.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r18.0<1;1,0>:d    0:w               {F@1}
(~f1.0) sel (8|M0)               r23.0<1>:f    r15.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f1.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r5.6<1>:hf    0x1:hf                             
        and (8|M0)    (eq)f0.0   null<1>:d     r26.0<1;1,0>:d    8388607:d              
(f0.1)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    0:w               {F@1}
(f1.1)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r19.0<1>:f    r5.4<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.1   r18.0<1>:d    r24.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r28.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.7<1>:uw    f0.1<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r36.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r25.0<1;1,0>:d    8388607:d              
        and (8|M0)    (eq)f0.1   r27.0<1>:d    r23.0<1;1,0>:d    2139095040:d              
(f1.0)  mov (8|M0)               r19.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.12<1>:uw   f0.1<0;1,0>:uw                  
        and (8|M0)    (eq)f0.0   null<1>:d     r24.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r22.0<1>:f    r5.4<0;1,0>:f     1.0:f              
(f1.0)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r5.12<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r18.0<1;1,0>:d    0:w              
        or (8|M0)     (ne)f1.1   null<1>:uw    r29.0<1;1,0>:uw   r28.0<1;1,0>:uw 
(f0.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r23.0<1;1,0>:d    8388607:d              
(f1.0)  sel (8|M0)               r18.0<1>:f    r5.4<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f1.0<1>:uw    r5.7<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r36.0<1;1,0>:uw   r31.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$14.dst}
(W)     mov (1|M0)               r5.13<1>:uw   f0.0<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r32.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r27.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.7<1>:uw    f1.0<0;1,0>:uw                  
(W)     mov (1|M0)               f1.0<1>:uw    r5.13<0;1,0>:uw                  {I@4}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r27.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r5.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    r26.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r32.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@6}
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r5.14<0;1,0>:uw                  {I@3}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {$2}
(f0.0)  sel (8|M0)               r31.0<1>:uw   r5.6<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r14.0<1>:f    r25.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
(f1.0)  mov (8|M0)               r18.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r31.0<1;1,0>:uw   r29.0<1;1,0>:uw  {I@1}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$1.dst}
(W)     not (1|M0)               f1.0<1>:uw    r5.7<0;1,0>:uw                   {F@2}
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {$3}
        mul (8|M0)               acc3.0<1>:f   r15.0<1;1,0>:f    acc0.0<1;1,0>:f  {$2.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r26.0<1;1,0>:f  
        mul (8|M0)               r8.0<1>:f     r24.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc3.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@3,$4}
        mul (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$3.dst}
(f1.1)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@6,$5}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r24.0<1;1,0>:f   {I@2}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    0.0:f               {Compacted,F@5}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc2.0<1;1,0>:f   r23.0<1;1,0>:f   {I@1}
(f1.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc2.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r30.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,F@2}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:d    r20.0<1;1,0>:d    12:w               {Compacted}
        add (8|M0)               acc2.0<1>:f   r9.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r30.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f0.0)  mov (8|M0)               r7.0<1>:f     1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r17.2<0;1,0>:ud  {I@3}
(W)     add (1|M0)               r5.3<1>:d     r6.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@3}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r7:1    a0.0        0x2200B704           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f1.1) goto (8|M0)                          L24480                  L24480                
L22048:
        add3 (8|M0)              r26.0<1>:d    r16.3<0;0>:d      r20.0<1;0>:d      12:w              
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r7.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        add (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     1:w               {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        shl (8|M0)               r16.0<1>:d    r10.0<1;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r6.0<1>:d     r8.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r14.0<1>:d    r7.0<1;1,0>:d     3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r9.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@6}
        shl (8|M0)               r15.0<1>:d    r26.0<1;1,0>:d    4:w               {Compacted}
        or (8|M0)                r13.0<1>:d    r16.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@6}
(W)     shl (1|M0)               r7.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@6}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@6}
(W)     mach (1|M0)              r6.0<1>:d     r9.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@7}
        send.slm (8|M0)          r23      r13     null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.ugm (1|M0)          r29      r7      null:0  a0.2        0x2210C500           {ExBSO,A@4,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$8.src}
        send.ugm (8|M0)          r7       r15     null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     shl (1|M0)               r15.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,$9.src}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mach (1|M0)              r6.0<1>:d     r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:d    128:w               {Compacted}
(W)     send.ugm (1|M0)          r28      r15     null:0  a0.2        0x2210C500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        send.slm (8|M0)          r22      r14     null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:d    256:w               {Compacted,$11.src}
(W)     shl (1|M0)               r15.0<1>:d    r5.3<0;1,0>:d     2:w               {Compacted,$10.src}
        send.slm (8|M0)          r19      r14     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r14.0<1>:d    r13.0<1;1,0>:d    384:w               {Compacted,$12.src}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r18      r14     null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        rndz (8|M0)              r16.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
(W)     send.ugm (1|M0)          r31      r15     null:0  a0.2        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r16.0<1;0>:f      r5.2<0>:f        {Compacted,F@2}
        rndz (8|M0)              r24.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r5.1<0>:f        {Compacted}
        rndz (8|M0)              r25.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r22.0<1;0>:f     r24.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
(W)     shl (1|M0)               r6.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r5.1<0>:f        {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r19.0<1;0>:f     r25.0<1;0>:f      r5.2<0>:f        {Compacted,F@5}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r30      r6      null:0  a0.2        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r16.0<1>:f    r16.0<1;1,0>:f                   {$0}
        rndz (8|M0)              r20.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r25.0<1;0>:f      r5.1<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        math.exp (8|M0)          r15.0<1>:f    r24.0<1;1,0>:f                   {$2}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        mad (8|M0)               acc1.0<1>:f   -r18.0<1;0>:f     r20.0<1;0>:f      r5.2<0>:f        {Compacted,F@4}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r24.0<1>:f    r17.0<1;1,0>:f                   {@5,$3}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$0.dst}
        math.exp (8|M0)          r21.0<1>:f    r14.0<1;1,0>:f                   {@3,$4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r5.1<0>:f        {Compacted}
        sync.nop                             null                             {Compacted,F@2}
        math.exp (8|M0)          r13.0<1>:f    r25.0<1;1,0>:f                   {$5}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r19.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r16.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
(f0.1)  mov (8|M0)               r16.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r14.0<1>:f    r20.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r17.0<1>:f    r17.0<1;1,0>:f                   {@5,$7}
(f0.0)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r19.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r22.0<1>:f    r16.0<1;1,0>:f    inf:f               {F@6}
        add (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(~f0.1) sel (8|M0)               r21.0<1>:f    r15.0<1;1,0>:f    inf:f               {F@4}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r18.0<1;1,0>:f    105.0:f              
(f1.0)  mov (8|M0)               r13.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$6.dst}
        and (8|M0)    (eq)f0.1   r15.0<1>:d    r22.0<1;1,0>:d    2139095040:d               {A@4}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r18.0<1;1,0>:f    -105.0:f              
(~f0.0) sel (8|M0)               r20.0<1>:f    r13.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f0.0   r13.0<1>:d    r21.0<1;1,0>:d    2139095040:d               {F@1}
        add (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   null<1>:d     r22.0<1;1,0>:d    8388607:d               {F@1}
(W)     mov (1|M0)               r5.2<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r5.6<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(~f1.0) sel (8|M0)               r19.0<1>:f    r14.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r15.0<1;1,0>:ud   0x64000000:ud              {A@1}
(W)     mov (1|M0)               r5.2<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r15.0<1;1,0>:d    0:w               {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r5.2<0;1,0>:uw    0x0:uw              {$15.src}
(W)     mov (1|M0)               f1.1<1>:uw    r5.6<0;1,0>:uw                   {I@4}
(f0.1)  sel (8|M0)               r17.0<1>:f    r5.2<0;1,0>:f     1.0:f               {F@1}
(f1.0)  mov (8|M0)               r17.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r13.0<1;1,0>:d    0:w               {F@1}
(f0.0)  sel (8|M0)               r24.0<1>:uw   r5.2<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r16.0<1>:f    r5.2<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.0   r15.0<1>:d    r20.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r13.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r21.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r5.3<1>:uw    f1.0<0;1,0>:uw                  
(f1.0)  sel (8|M0)               r27.0<1>:uw   r5.2<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f1.0   r23.0<1>:d    r19.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r16.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r15.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r25.0<1>:uw   r5.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.6<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r20.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r18.0<1>:f    r5.2<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r18.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r5.6<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r15.0<1;1,0>:d    0:w              
        or (8|M0)     (ne)f0.0   null<1>:uw    r24.0<1;1,0>:uw   r6.0<1;1,0>:uw  
(f0.1)  sel (8|M0)               r6.0<1>:uw    r5.2<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r19.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r15.0<1>:f    r5.2<0;1,0>:f     1.0:f               {I@4}
(W)     mov (1|M0)               f1.1<1>:uw    r5.3<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r27.0<1;1,0>:uw   r25.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted,$8.dst}
(W)     mov (1|M0)               r5.7<1>:uw    f0.1<0;1,0>:uw                  
(f1.0)  sel (8|M0)               r29.0<1>:uw   r5.2<0;1,0>:uw    0x0:uw              {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.3<1>:uw    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r5.7<0;1,0>:uw                   {I@4}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r23.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r5.8<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r29.0<1;1,0>:uw   r6.0<1;1,0>:uw   {I@6}
(f1.1)  sel (8|M0)               r6.0<1>:uw    r5.2<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r5.8<0;1,0>:uw                   {I@3}
        mul (8|M0)               r14.0<1>:f    r22.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r23.0<1>:uw   r5.2<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r13.0<1>:f    r21.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@3,$11}
(f1.1)  mov (8|M0)               r15.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r23.0<1;1,0>:uw   r6.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$10.dst}
(W)     not (1|M0)               f1.1<1>:uw    r5.3<0;1,0>:uw                   {F@2}
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$14.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r13.0<1>:f    r13.0<1;1,0>:f                   {$12}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r22.0<1;1,0>:f  
        mul (8|M0)               r8.0<1>:f     r20.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        math.inv (8|M0)          r8.0<1>:f     r8.0<1;1,0>:f                    {@4,$13}
        mul (8|M0)               r7.0<1>:f     r19.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r21.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@6,$14}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
(f0.0)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r8.0<1;1,0>:f     acc2.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r13.0<1>:f    1.0:f                              
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        add (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,F@3}
(f1.0)  mov (8|M0)               r8.0<1>:f     1.0:f                              
(W)     mul (1|M0)               acc0.0<1>:d   r26.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,A@2}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,F@2}
(W)     mach (1|M0)              r6.0<1>:d     r26.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(f0.1)  mov (8|M0)               r7.0<1>:f     1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted,I@2}
        add (8|M0)               r7.0<1>:f     acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@1}
(W)     shl (1|M0)               r6.0<1>:d     r6.0<0;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r6      r7:1    a0.0        0x2200B704           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L24480:
        join (8|M0)                          L24496                                
L24496:
(W)     mov (8|M0)               r112.0<1>:f   r4.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L24520:
(W)     mov (16|M0)              null<1>:ud    0x1054E7F0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x31A267:ud                             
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
