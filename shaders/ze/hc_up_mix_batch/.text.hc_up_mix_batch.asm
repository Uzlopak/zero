L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r97.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r97.8<0;1,0>:ub   3:w               {A@1}
(W)     shr (1|M0)               r89.4<1>:ud   r97.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r89.6<1>:d    r97.1<0;1,0>:d                  
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     24:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r89.4<0;1,0>:d    r5.10<0;1,0>:uw  {I@4}
(W)     shl (1|M0)               r89.7<1>:d    r89.6<0;1,0>:d    5:w               {I@4}
        add (8|M0)               r122.0<1>:d   r3.0<0;1,0>:d     r4.0<1;1,0>:w    {I@3}
(W)     mach (1|M0)              r5.0<1>:d     r89.4<0;1,0>:d    r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r89.7<0;0>:d      r122.0<1>:d      {I@2}
(W)     shl (1|M0)               r89.3<1>:d    r97.6<0;1,0>:d    3:w              
        mul (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:ud    0xD4:uw              {I@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     add (1|M0)               r7.1<1>:d     r5.4<0;1,0>:d     -r89.3<0;1,0>:d  {I@2}
        add3 (8|M0)              r10.0<1>:d    r6.0<0;0>:d       r9.0<1;0>:d       208:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r89.5<1>:ud   r7.1<0;1,0>:ud    0x8:uw              {I@2}
        send.ugm (8|M0)          r2       r10     null:0  a0.0        0x22100B00           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     add (1|M0)               r3.0<1>:d     r89.5<0;1,0>:d    -1:w               {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r89.3<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     cmp (1|M0)    (ne)f0.1   r3.1<1>:d     r3.0<0;1,0>:d     0:w               {I@2}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r3.0<0;1,0>:ud    0x2:uw             
(W)     sel (1|M0)    (lt)f0.0   r10.0<1>:ud   r3.0<0;1,0>:ud    0x3:uw              {$4.src}
(W)     or (1|M0)                r8.0<1>:d     r89.3<0;1,0>:d    r7.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r4.0<1>:d     -r3.1<0;1,0>:d                  
(W)     mach (1|M0)              r103.0<1>:ud  r89.3<0;1,0>:ud   r5.6<0;1,0>:ud  
(W)     or (1|M0)                r5.0<1>:d     r4.0<0;1,0>:d     r89.3<0;1,0>:d   {Compacted,I@2}
(W)     or (1|M0)                r11.0<1>:d    r89.3<0;1,0>:d    r10.0<0;1,0>:d   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.1<1>:ud    r3.0<0;1,0>:ud    0x4:uw             
(W)     mul (1|M0)               acc0.0<1>:ud  r5.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r101.0<1>:ud  r5.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r8.0<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r3.0<0;1,0>:ud    0x5:uw             
(W)     or (1|M0)                r4.0<1>:d     r89.3<0;1,0>:d    r3.1<0;1,0>:d    {I@5}
(W)     mach (1|M0)              r100.0<1>:ud  r8.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     sel (1|M0)    (lt)f0.0   r8.0<1>:ud    r3.0<0;1,0>:ud    0x6:uw             
(W)     or (1|M0)                r7.1<1>:d     r89.3<0;1,0>:d    r5.0<0;1,0>:d    {I@5}
(W)     mach (1|M0)              r99.0<1>:ud   r11.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r11.0<1>:ud   r3.0<0;1,0>:ud    0x7:uw             
(W)     or (1|M0)                r10.0<1>:d    r89.3<0;1,0>:d    r8.0<0;1,0>:d    {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.0<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     or (1|M0)                r12.0<1>:d    r89.3<0;1,0>:d    r11.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r98.0<1>:ud   r4.0<0;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.1<0;1,0>:ud    r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r89.0<1>:ud   r7.1<0;1,0>:ud    r5.6<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r10.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@6}
(W)     mach (1|M0)              r83.0<1>:ud   r10.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r12.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@6}
        mov (8|M0)               r118.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r117.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r114.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r113.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r83.4<1>:d    0:w                              
        add (8|M0)               r106.0<1>:d   r6.0<0;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r119.0<1>:d   r6.0<0;0>:d       r9.0<1;0>:d       128:w              
(W)     mach (1|M0)              r102.0<1>:ud  r12.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
        mov (8|M0)               r4.0<1>:uw    r2.0<2;1,0>:uw                   {$4.dst}
        mov (8|M0)               r107.0<1>:f   r4.0<1;1,0>:hf                   {I@1}
L1184:
(W)     shl (1|M0)               r4.0<1>:d     r83.4<0;1,0>:d    3:w               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r83.5<1>:d    r83.4<0;1,0>:d    6:w              
        add3 (8|M0)              r2.0<1>:d     r106.0<1;0>:d     r4.0<0;0>:d       192:w               {I@3}
(W)     shl (1|M0)               r89.2<1>:d    r83.4<0;1,0>:d    5:w              
        send.ugm (8|M0)          r95      r2      null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     shl (1|M0)               r89.1<1>:d    r83.4<0;1,0>:d    7:w              
(W)     mov (1|M0)               r83.3<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r83.2<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r83.7<1>:d    8:w                              
(W)     mov (1|M0)               r83.6<1>:d    16:w                              
(W)     mov (1|M0)               r83.1<1>:d    0:w                              
        add (8|M0)               r110.0<1>:d   r106.0<1;1,0>:d   r83.5<0;1,0>:d   {Compacted}
L1368:
(W)     shl (1|M0)               r4.0<1>:d     r83.1<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r2.0<1>:d     r119.0<1;0>:d     r89.2<0;0>:d      r4.0<0>:d        {I@2}
        add3 (8|M0)              r3.0<1>:d     r106.0<1;0>:d     r83.5<0;0>:d      r4.0<0>:d       
        add3 (8|M0)              r12.0<1>:d    r110.0<1;0>:d     r4.0<0;0>:d       32:w              
        send.ugm (8|M0)          r8       r2      null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r3      null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r12     null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     or (1|M0)                r5.0<1>:d     r89.1<0;1,0>:d    r4.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.1<1>:d     r5.0<0;1,0>:d     r103.0<0;1,0>:d  {Compacted,I@2}
(W)     add (1|M0)               r5.2<1>:d     r5.0<0;1,0>:d     r101.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r5.3<1>:d     r5.0<0;1,0>:d     r100.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r7.1<1>:d     r5.0<0;1,0>:d     r99.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r7.2<1>:d     r5.0<0;1,0>:d     r98.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r7.3<1>:d     r5.0<0;1,0>:d     r89.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r7.4<1>:d     r5.0<0;1,0>:d     r83.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r5.0<0;1,0>:d     r102.0<0;1,0>:d  {Compacted,$6.src}
(W)     or (1|M0)                r2.1<1>:d     r5.0<0;1,0>:d     32:w               {Compacted}
(W)     or (1|M0)                r4.2<1>:d     r5.0<0;1,0>:d     64:w               {Compacted}
(W)     shl (1|M0)               r2.2<1>:d     r5.1<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.3<1>:d     r5.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.4<1>:d     r5.3<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.5<1>:d     r7.1<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.6<1>:d     r7.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.7<1>:d     r7.3<0;1,0>:d     2:w               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
(W)     shl (1|M0)               r3.0<1>:d     r7.4<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     add (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     r103.0<0;1,0>:d  {I@7}
(W)     add (1|M0)               r3.3<1>:d     r2.1<0;1,0>:d     r101.0<0;1,0>:d 
(W)     add (1|M0)               r3.4<1>:d     r2.1<0;1,0>:d     r100.0<0;1,0>:d 
(W)     add (1|M0)               r3.5<1>:d     r2.1<0;1,0>:d     r99.0<0;1,0>:d  
(W)     add (1|M0)               r3.6<1>:d     r2.1<0;1,0>:d     r98.0<0;1,0>:d  
(W)     add (1|M0)               r3.7<1>:d     r2.1<0;1,0>:d     r89.0<0;1,0>:d  
(W)     add (1|M0)               r4.0<1>:d     r2.1<0;1,0>:d     r83.0<0;1,0>:d   {Compacted}
(W)     add (1|M0)               r4.1<1>:d     r2.1<0;1,0>:d     r102.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r2.2<0;1,0>:d     r5.7<0;1,0>:d    {$8.src}
(W)     add (1|M0)               r13.0<1>:d    r2.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r16.0<1>:d    r2.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r7.1<1>:d     r4.2<0;1,0>:d     r103.0<0;1,0>:d 
(W)     add (1|M0)               r17.0<1>:d    r2.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r18.0<1>:d    r2.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r19.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r20.0<1>:d    r3.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r4.2<0;1,0>:d     r101.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r21.0<1>:d    r3.1<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r4.3<1>:d     r3.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.4<1>:d     r3.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.5<1>:d     r3.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.6<1>:d     r3.5<0;1,0>:d     2:w              
(W)     shl (1|M0)               r4.7<1>:d     r3.6<0;1,0>:d     2:w              
(W)     shl (1|M0)               r5.1<1>:d     r3.7<0;1,0>:d     2:w              
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r2.1<1>:d     r4.2<0;1,0>:d     r100.0<0;1,0>:d 
(W)     shl (1|M0)               r5.3<1>:d     r4.1<0;1,0>:d     2:w              
(W)     add (1|M0)               r2.2<1>:d     r4.2<0;1,0>:d     r99.0<0;1,0>:d  
(W)     add (1|M0)               r2.3<1>:d     r4.2<0;1,0>:d     r98.0<0;1,0>:d  
(W)     add (1|M0)               r2.4<1>:d     r4.2<0;1,0>:d     r89.0<0;1,0>:d  
(W)     add (1|M0)               r2.5<1>:d     r4.2<0;1,0>:d     r83.0<0;1,0>:d  
(W)     add (1|M0)               r2.6<1>:d     r4.2<0;1,0>:d     r102.0<0;1,0>:d 
(W)     send.ugm (1|M0)          r24      r12     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r13     null:0  a0.0        0x2210C500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r16     null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r17     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r18     null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r19     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r20     null:0  a0.0        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r21     null:0  a0.0        0x2210C500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     shl (1|M0)               r2.7<1>:d     r7.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r22.0<1>:d    r4.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r23.0<1>:d    r4.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r26.0<1>:d    r4.6<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r27.0<1>:d    r4.7<0;1,0>:d     r5.7<0;1,0>:d   
(W)     shl (1|M0)               r3.2<1>:d     r2.1<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.3<1>:d     r2.2<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.4<1>:d     r2.3<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.5<1>:d     r2.4<0;1,0>:d     2:w              
(W)     shl (1|M0)               r3.6<1>:d     r2.5<0;1,0>:d     2:w              
(W)     add (1|M0)               r12.0<1>:d    r5.1<0;1,0>:d     r5.7<0;1,0>:d    {$9.src}
(W)     shl (1|M0)               r3.7<1>:d     r2.6<0;1,0>:d     2:w              
(W)     add (1|M0)               r13.0<1>:d    r5.2<0;1,0>:d     r5.7<0;1,0>:d    {$10.src}
(W)     add (1|M0)               r16.0<1>:d    r5.3<0;1,0>:d     r5.7<0;1,0>:d    {$11.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r17      r22     null:0  a0.0        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.ugm (1|M0)          r20      r23     null:0  a0.0        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r4       r3      null:0  a0.0        0x2210C500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.ugm (1|M0)          r21      r26     null:0  a0.0        0x2210C500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r27     null:0  a0.0        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r41      r12     null:0  a0.0        0x2210C500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r13     null:0  a0.0        0x2210C500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r16     null:0  a0.0        0x2210C500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r18.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d    {$13.src}
(W)     add (1|M0)               r19.0<1>:d    r3.1<0;1,0>:d     r5.7<0;1,0>:d    {$14.src}
(W)     add (1|M0)               r30.0<1>:d    r3.2<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r31.0<1>:d    r3.3<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r34.0<1>:d    r3.4<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r35.0<1>:d    r3.5<0;1,0>:d     r5.7<0;1,0>:d   
(W)     add (1|M0)               r22.0<1>:d    r3.6<0;1,0>:d     r5.7<0;1,0>:d    {$1.src}
(W)     add (1|M0)               r23.0<1>:d    r3.7<0;1,0>:d     r5.7<0;1,0>:d    {$2.src}
(W)     send.ugm (1|M0)          r48      r18     null:0  a0.0        0x2210C500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r49      r19     null:0  a0.0        0x2210C500           {ExBSO,A@7,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r12      r30     null:0  a0.0        0x2210C500           {ExBSO,A@6,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.src}
(W)     send.ugm (1|M0)          r13      r31     null:0  a0.0        0x2210C500           {ExBSO,A@5,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.ugm (1|M0)          r16      r34     null:0  a0.0        0x2210C500           {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r35     null:0  a0.0        0x2210C500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r53      r22     null:0  a0.0        0x2210C500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r23     null:0  a0.0        0x2210C500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shl (8|M0)               r57.0<1>:d    r8.0<1;1,0>:d     4:w               {Compacted,$6.dst}
        shl (8|M0)               r60.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r10.0<1;0>:ud     r83.2<0;0>:ud     r57.0<1>:ud      {A@1} // s0&s1|s2
        and (8|M0)               r61.0<1>:d    r8.0<1;1,0>:d     808464432:d              
        shr (8|M0)               acc0.0<1>:ud  r10.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,$8.dst}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   r14.0<1;0>:ud     r83.2<0;0>:ud     r60.0<1>:ud      {I@4} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r57.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r65.0<1>:d    r9.0<1;1,0>:d     4:w               {Compacted}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   acc0.0<1;0>:ud    r83.2<0;0>:ud     r61.0<1>:ud      {I@5} // s0&s1|s2
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r22.0<1>:d    r60.0<1;1,0>:d    1616928864:d               {I@4}
        sync.nop                             null                             {Compacted,$10.src}
        xor (8|M0)               r19.0<2>:b    r2.0<4;1,0>:b     -128:w               {I@4}
        shr (8|M0)               r64.0<1>:ud   r8.0<1;1,0>:ud    2:w              
        shl (8|M0)               r57.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted}
        xor (8|M0)               r27.0<2>:b    r2.1<4;1,0>:b     -128:w               {$5.src}
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    808464432:d               {I@7}
        sync.nop                             null                             {Compacted,$13.src}
        add (8|M0)               r34.0<1>:d    r61.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$12.src}
        xor (8|M0)               r31.0<2>:b    r22.0<4;1,0>:b    -128:w               {I@7}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r30.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w              
        xor (8|M0)               r38.0<2>:b    r2.2<4;1,0>:b     -128:w              
        xor (8|M0)               r42.0<2>:b    r22.1<4;1,0>:b    -128:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    808464432:d               {I@7}
        and (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r39.0<4>:ub   r27.0<2;1,0>:ub                  {I@7}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r11.0<1;0>:ud     r83.2<0;0>:ud     r65.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r43.0<4>:ub   r31.0<2;1,0>:ub                  {I@7}
        xor (8|M0)               r19.0<2>:b    r34.0<4;1,0>:b    -128:w              
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r18.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        xor (8|M0)               r46.0<2>:b    r2.3<4;1,0>:b     -128:w              
        xor (8|M0)               r51.0<2>:b    r22.2<4;1,0>:b    -128:w              
        and (8|M0)               r61.0<1>:d    r9.0<1;1,0>:d     808464432:d              
        xor (8|M0)               r55.0<2>:b    r34.1<4;1,0>:b    -128:w              
        bfn.0xF8 (8|M0)          r64.0<1>:ud   acc0.0<1;0>:ud    r83.2<0;0>:ud     r64.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r57.0<1>:ud   r15.0<1;0>:ud     r83.2<0;0>:ud     r57.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r54.0<1>:f    r39.0<4;1,0>:b                   {I@7}
        add (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r62.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r63.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   r83.3<0;0>:f      r18.0<1;0>:f      r24.0<0>:f       {Compacted,A@3}
        mad (8|M0)               acc1.0<1>:f   r83.3<0;0>:f      r18.0<1;0>:f      r25.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc2.0<1>:f   r83.3<0;0>:f      r18.0<1;0>:f      r28.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc3.0<1>:f   r83.3<0;0>:f      r18.0<1;0>:f      r29.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r58.0<1>:f    r83.3<0;0>:f      r18.0<1;0>:f      r32.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r59.0<1>:f    r83.3<0;0>:f      r18.0<1;0>:f      r33.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r31.0<1>:f    r83.3<0;0>:f      r18.0<1;0>:f      r36.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r60.0<1>:f    r83.3<0;0>:f      r18.0<1;0>:f      r37.0<0>:f       {Compacted,$0.dst}
        mov (8|M0)               r26.0<4>:ub   r38.0<2;1,0>:ub                  {$4.src}
        mov (8|M0)               r39.0<4>:ub   r42.0<2;1,0>:ub                  {F@7}
        shr (8|M0)               r38.0<1>:ud   r11.0<1;1,0>:ud   4:w              
        shr (8|M0)               r68.0<1>:ud   r9.0<1;1,0>:ud    2:w              
        xor (8|M0)               r8.0<2>:b     r22.3<4;1,0>:b    -128:w              
        mov (8|M0)               r67.0<4>:ub   r46.0<2;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r51.0<2;1,0>:ub                 
        add (8|M0)               r57.0<1>:d    r57.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r3.0<1>:d     r65.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r66.0<2>:b    r65.0<4;1,0>:b    -128:w              
        mov (8|M0)               r71.0<1>:f    r63.0<4;1,0>:b                   {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r24.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r25.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r28.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r58.0<1;0>:f      r54.0<1;0>:f      r32.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r78.0<1>:f    r59.0<1;0>:f      r54.0<1;0>:f      r33.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r19.0<1>:f    r31.0<1;0>:f      r54.0<1;0>:f      r36.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r79.0<1>:f    r60.0<1;0>:f      r54.0<1;0>:f      r37.1<0>:f       {Compacted,F@7}
        mov (8|M0)               r74.0<1>:f    r26.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r9.0<1>:f     r83.3<0;0>:f      r62.0<1;0>:f      r4.0<0>:f        {Compacted,I@7}
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r38.0<1;0>:ud     r83.2<0;0>:ud     r61.0<1>:ud      // s0&s1|s2
        mad (8|M0)               r11.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r17.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r30.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r20.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r42.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r21.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r43.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r40.0<0>:f       {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               r46.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r41.0<0>:f       {Compacted,I@6}
        mad (8|M0)               r31.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r44.0<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r83.3<0;0>:f      r62.0<1;0>:f      r45.0<0>:f       {Compacted}
        xor (8|M0)               r27.0<2>:b    r34.2<4;1,0>:b    -128:w              
        mov (8|M0)               r26.0<1>:f    r39.0<4;1,0>:b                  
        mov (8|M0)               r39.0<4>:ub   r55.0<2;1,0>:ub                  {F@1}
        and (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    808464432:d              
        mov (8|M0)               r75.0<1>:f    r67.0<4;1,0>:b                  
        mov (8|M0)               r90.0<1>:f    r10.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r23.0<1>:d    r57.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r14.0<2>:b    r57.0<4;1,0>:b    -128:w              
        xor (8|M0)               r51.0<2>:b    r3.1<4;1,0>:b     -128:w               {I@7}
        shr (8|M0)               r50.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        mov (8|M0)               r58.0<4>:ub   r66.0<2;1,0>:ub                  {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r74.0<1;0>:f      r24.2<0>:f       {Compacted}
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    1616928864:d               {I@7}
        mad (8|M0)               r59.0<1>:f    acc1.0<1;0>:f     r74.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    acc3.0<1;0>:f     r74.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r77.0<1;0>:f      r74.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r78.0<1;0>:f      r74.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    r19.0<1;0>:f      r74.0<1;0>:f      r36.2<0>:f       {Compacted,I@7}
        mad (8|M0)               r65.0<1>:f    r79.0<1;0>:f      r74.0<1;0>:f      r37.2<0>:f       {Compacted}
        mov (8|M0)               r94.0<1>:f    r39.0<4;1,0>:b                  
        xor (8|M0)               r57.0<2>:b    r34.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc1.0<1>:f   r9.0<1;0>:f       r26.0<1;0>:f      r4.1<0>:f        {Compacted}
        mov (8|M0)               r18.0<4>:ub   r8.0<2;1,0>:ub                  
        mad (8|M0)               r66.0<1>:f    r11.0<1;0>:f      r26.0<1;0>:f      r17.1<0>:f       {Compacted,I@4}
        mad (8|M0)               acc3.0<1>:f   r30.0<1;0>:f      r26.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r42.0<1;0>:f      r26.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r43.0<1;0>:f      r26.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r46.0<1;0>:f      r26.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r31.0<1;0>:f      r26.0<1;0>:f      r44.1<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r47.0<1;0>:f      r26.0<1;0>:f      r45.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r83.3<0;0>:f      r71.0<1;0>:f      r48.0<0>:f       {Compacted}
        mov (8|M0)               r8.0<4>:ub    r27.0<2;1,0>:ub                 
        mad (8|M0)               r10.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r49.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r11.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r12.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r42.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r13.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r43.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r16.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r46.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r52.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r74.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r53.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               r26.0<1>:f    r83.3<0;0>:f      r71.0<1;0>:f      r56.0<0>:f       {Compacted,$0.dst}
(W)     shl (1|M0)               r5.1<1>:d     r83.1<0;1,0>:d    2:w               {Compacted}
        bfn.0xF8 (8|M0)          r68.0<1>:ud   r50.0<1;0>:ud     r83.2<0;0>:ud     r68.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r35.0<1>:d    r61.0<1;1,0>:d                   {I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r4.2<0>:f        {Compacted}
        xor (8|M0)               r30.0<2>:b    r3.2<4;1,0>:b     -128:w              
        mad (8|M0)               r31.0<1>:f    acc0.0<1;0>:f     r75.0<1;0>:f      r24.3<0>:f       {Compacted}
        mov (8|M0)               r47.0<1>:f    r58.0<4;1,0>:b                  
        mov (8|M0)               r91.0<1>:f    r18.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r27.0<4>:ub   r51.0<2;1,0>:ub                 
        mad (8|M0)               r39.0<1>:f    r59.0<1;0>:f      r75.0<1;0>:f      r25.3<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r60.0<1;0>:f      r75.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r38.0<1;0>:f      r75.0<1;0>:f      r29.3<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r62.0<1;0>:f      r75.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r63.0<1;0>:f      r75.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r55.0<1;0>:f      r75.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r65.0<1;0>:f      r75.0<1;0>:f      r37.3<0>:f       {Compacted}
        xor (8|M0)               r50.0<2>:b    r23.1<4;1,0>:b    -128:w              
        mad (8|M0)               r15.0<1>:f    acc2.0<1;0>:f     r94.0<1;0>:f      r48.1<0>:f       {Compacted}
        mov (8|M0)               r54.0<4>:ub   r14.0<2;1,0>:ub                 
        mad (8|M0)               r51.0<1>:f    r66.0<1;0>:f      r90.0<1;0>:f      r17.2<0>:f       {Compacted,I@3}
        mad (8|M0)               r77.0<1>:f    acc3.0<1;0>:f     r90.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r69.0<1;0>:f      r90.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r70.0<1;0>:f      r90.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r72.0<1;0>:f      r90.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    r19.0<1;0>:f      r90.0<1;0>:f      r44.2<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r73.0<1;0>:f      r90.0<1;0>:f      r45.2<0>:f       {Compacted}
        xor (8|M0)               r55.0<2>:b    r61.0<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r62.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r14.0<4>:ub   r57.0<2;1,0>:ub                 
        mad (8|M0)               r18.0<1>:f    r10.0<1;0>:f      r94.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    r11.0<1;0>:f      r94.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r42.0<1;0>:f      r94.0<1;0>:f      r13.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r43.0<1;0>:f      r94.0<1;0>:f      r16.1<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r46.0<1;0>:f      r94.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r74.0<1;0>:f      r94.0<1;0>:f      r53.1<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r26.0<1;0>:f      r94.0<1;0>:f      r56.1<0>:f       {Compacted}
(W)     and (1|M0)               r5.2<1>:d     r5.1<0;1,0>:d     8:w              
        mad (8|M0)               r2.0<1>:f     acc1.0<1;0>:f     r91.0<1;0>:f      r4.3<0>:f        {Compacted}
        xor (8|M0)               r59.0<2>:b    r3.3<4;1,0>:b     -128:w              
        mov (8|M0)               r82.0<1>:f    r27.0<4;1,0>:b                  
        xor (8|M0)               r60.0<2>:b    r23.2<4;1,0>:b    -128:w              
        mad (8|M0)               acc1.0<1>:f   r31.0<1;0>:f      r47.0<1;0>:f      r24.4<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r54.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r8.0<4>:ub    r30.0<2;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   r39.0<1;0>:f      r47.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r84.0<1;0>:f      r47.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r85.0<1;0>:f      r47.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r86.0<1;0>:f      r47.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r87.0<1;0>:f      r47.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r71.0<1;0>:f      r47.0<1;0>:f      r36.4<0>:f       {Compacted,I@5}
        mad (8|M0)               r26.0<1>:f    r88.0<1;0>:f      r47.0<1;0>:f      r37.4<0>:f       {Compacted}
        mov (8|M0)               r74.0<1>:f    r14.0<4;1,0>:b                  
        mov (8|M0)               r3.0<4>:ub    r50.0<2;1,0>:ub                 
        xor (8|M0)               r27.0<2>:b    r35.1<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r54.0<4>:ub   r55.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r30.0<1>:f    r51.0<1;0>:f      r91.0<1;0>:f      r17.3<0>:f       {Compacted,I@4}
        mad (8|M0)               r31.0<1>:f    r77.0<1;0>:f      r91.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r78.0<1;0>:f      r91.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r38.0<1;0>:f      r91.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r79.0<1;0>:f      r91.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r70.0<1>:f    r80.0<1;0>:f      r91.0<1;0>:f      r44.3<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    r81.0<1;0>:f      r91.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r15.0<1;0>:f      r62.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r18.0<1;0>:f      r62.0<1;0>:f      r49.2<0>:f       {Compacted,I@3}
        mad (8|M0)               r51.0<1>:f    r58.0<1;0>:f      r62.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r65.0<1;0>:f      r62.0<1;0>:f      r13.2<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r66.0<1;0>:f      r62.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r67.0<1;0>:f      r62.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               r78.0<1>:f    r19.0<1;0>:f      r62.0<1;0>:f      r53.2<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r69.0<1;0>:f      r62.0<1;0>:f      r56.2<0>:f       {Compacted}
(W)     bfn.0xF8 (1|M0)          r7.1<1>:ud    r5.1<0;0>:ud      r83.7<0;0>:ud     r83.6<0>:ud      // s0&s1|s2
        xor (8|M0)               r22.0<2>:b    r35.2<4;1,0>:b    -128:w              
        shr (8|M0)               r72.0<1>:ud   r95.0<1;1,0>:ud   r5.2<0;1,0>:d    {$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r24.5<0>:f       {Compacted}
        mov (8|M0)               r14.0<4>:ub   r59.0<2;1,0>:ub                 
        mov (8|M0)               r15.0<1>:f    r8.0<4;1,0>:b                   
        mad (8|M0)               r55.0<1>:f    acc2.0<1;0>:f     r82.0<1;0>:f      r25.5<0>:f       {Compacted,I@5}
        mad (8|M0)               r84.0<1>:f    acc3.0<1;0>:f     r82.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               r58.0<1>:f    acc0.0<1;0>:f     r82.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r43.0<1;0>:f      r82.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r46.0<1;0>:f      r82.0<1;0>:f      r33.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r57.0<1;0>:f      r82.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r26.0<1;0>:f      r82.0<1;0>:f      r37.5<0>:f       {Compacted}
        xor (8|M0)               r18.0<2>:b    r23.3<4;1,0>:b    -128:w              
        mov (8|M0)               r62.0<1>:f    r3.0<4;1,0>:b                   
        mad (8|M0)               r9.0<1>:f     r2.0<1;0>:f       r90.0<1;0>:f      r4.4<0>:f        {Compacted}
        mov (8|M0)               r8.0<4>:ub    r60.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r10.0<1>:f    r30.0<1;0>:f      r90.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r31.0<1;0>:f      r90.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r39.0<1;0>:f      r90.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r61.0<1;0>:f      r90.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r63.0<1;0>:f      r90.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r70.0<1;0>:f      r90.0<1;0>:f      r44.4<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r71.0<1;0>:f      r90.0<1;0>:f      r45.4<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r47.0<1;0>:f      r74.0<1;0>:f      r48.3<0>:f       {Compacted,I@2}
        mov (8|M0)               r3.0<4>:ub    r27.0<2;1,0>:ub                  {F@7}
        mov (8|M0)               r2.0<1>:f     r54.0<4;1,0>:b                  
        mad (8|M0)               r57.0<1>:f    r50.0<1;0>:f      r74.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r51.0<1;0>:f      r74.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r59.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r13.3<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r77.0<1;0>:f      r74.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r38.0<1;0>:f      r74.0<1;0>:f      r52.3<0>:f       {Compacted,I@2}
        mad (8|M0)               r61.0<1>:f    r78.0<1;0>:f      r74.0<1;0>:f      r53.3<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r79.0<1;0>:f      r74.0<1;0>:f      r56.3<0>:f       {Compacted}
        mov (8|M0)               r31.0<1>:f    r72.0<4;1,0>:b                  
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r15.0<1;0>:f      r24.6<0>:f       {Compacted}
        mov (8|M0)               r90.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r47.0<1>:f    r14.0<4;1,0>:b                  
        mov (8|M0)               r94.0<1>:f    r3.0<4;1,0>:b                    {I@1}
        mad (8|M0)               r54.0<1>:f    r55.0<1;0>:f      r15.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r84.0<1;0>:f      r15.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r58.0<1;0>:f      r15.0<1;0>:f      r29.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r65.0<1;0>:f      r15.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r66.0<1;0>:f      r15.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r67.0<1;0>:f      r15.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r85.0<1;0>:f      r15.0<1;0>:f      r37.6<0>:f       {Compacted}
        shr (8|M0)               r50.0<1>:ud   r95.0<1;1,0>:ud   r7.1<0;1,0>:d   
        mad (8|M0)               r51.0<1>:f    r9.0<1;0>:f       r62.0<1;0>:f      r4.5<0>:f        {Compacted}
        mov (8|M0)               r72.0<4>:ub   r18.0<2;1,0>:ub                 
        mov (8|M0)               r8.0<4>:ub    r22.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r14.0<1>:f    r10.0<1;0>:f      r62.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r11.0<1;0>:f      r62.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r19.0<1;0>:f      r62.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r42.0<1;0>:f      r62.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r43.0<1;0>:f      r62.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r46.0<1;0>:f      r62.0<1;0>:f      r44.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r26.0<1;0>:f      r62.0<1;0>:f      r45.5<0>:f       {Compacted}
        xor (8|M0)               r15.0<2>:b    r35.3<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               acc2.0<1>:f   r23.0<1;0>:f      r2.0<1;0>:f       r48.4<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r57.0<1;0>:f      r2.0<1;0>:f       r49.4<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r30.0<1;0>:f      r2.0<1;0>:f       r12.4<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r59.0<1;0>:f      r2.0<1;0>:f       r13.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r39.0<1;0>:f      r2.0<1;0>:f       r16.4<0>:f       {Compacted,I@3}
        mad (8|M0)               r19.0<1>:f    r60.0<1;0>:f      r2.0<1;0>:f       r52.4<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r61.0<1;0>:f      r2.0<1;0>:f       r53.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r69.0<1;0>:f      r2.0<1;0>:f       r56.4<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r63.0<1;0>:f      r47.0<1;0>:f      r24.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r54.0<1;0>:f      r47.0<1;0>:f      r25.7<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    acc3.0<1;0>:f     r47.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    acc0.0<1;0>:f     r47.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    acc1.0<1;0>:f     r47.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r86.0<1;0>:f      r47.0<1;0>:f      r33.7<0>:f       {Compacted}
        mad (8|M0)               r92.0<1>:f    r87.0<1;0>:f      r47.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               r93.0<1>:f    r38.0<1;0>:f      r47.0<1;0>:f      r37.7<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     r50.0<4;1,0>:b                  
        mad (8|M0)               r22.0<1>:f    r51.0<1;0>:f      r90.0<1;0>:f      r4.6<0>:f        {Compacted,I@2}
        mul (8|M0)               r26.0<1>:f    r107.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r2.0<1>:f     r72.0<4;1,0>:b                  
        mad (8|M0)               r23.0<1>:f    r14.0<1;0>:f      r90.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r73.0<1;0>:f      r90.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r74.0<1;0>:f      r90.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r75.0<1;0>:f      r90.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r65.0<1;0>:f      r90.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r66.0<1;0>:f      r90.0<1;0>:f      r44.6<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r67.0<1;0>:f      r90.0<1;0>:f      r45.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r48.5<0>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r8.0<4;1,0>:b                   
        mov (8|M0)               r33.0<4>:ub   r15.0<2;1,0>:ub                  {I@1}
        shr (8|M0)               r31.0<1>:ud   r96.0<1;1,0>:ud   r5.2<0;1,0>:d    {F@7}
        mad (8|M0)               r34.0<1>:f    r9.0<1;0>:f       r94.0<1;0>:f      r49.5<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r10.0<1;0>:f      r94.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r11.0<1;0>:f      r94.0<1;0>:f      r13.5<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r18.0<1;0>:f      r94.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r19.0<1;0>:f      r94.0<1;0>:f      r52.5<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r42.0<1;0>:f      r94.0<1;0>:f      r53.5<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r43.0<1;0>:f      r94.0<1;0>:f      r56.5<0>:f       {Compacted}
        mul (8|M0)               r55.0<1>:f    r107.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        mov (8|M0)               r39.0<1>:f    r33.0<4;1,0>:b                   {I@2}
        mad (8|M0)               r35.0<1>:f    r111.0<1;0>:f     r76.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r112.0<1;0>:f     r77.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r113.0<1;0>:f     r80.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r114.0<1;0>:f     r81.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r115.0<1;0>:f     r84.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r116.0<1;0>:f     r85.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r117.0<1;0>:f     r92.0<1;0>:f      r26.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r118.0<1;0>:f     r93.0<1;0>:f      r26.0<1>:f       {Compacted}
        mov (8|M0)               r18.0<1>:f    r31.0<4;1,0>:b                   {I@1}
        mad (8|M0)               r19.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r22.0<1;0>:f      r2.0<1;0>:f       r4.7<0>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r23.0<1;0>:f      r2.0<1;0>:f       r17.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r24.0<1;0>:f      r2.0<1;0>:f       r20.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r25.0<1;0>:f      r2.0<1;0>:f       r21.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r27.0<1;0>:f      r2.0<1;0>:f       r40.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r28.0<1;0>:f      r2.0<1;0>:f       r41.7<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r29.0<1;0>:f      r2.0<1;0>:f       r44.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r30.0<1;0>:f      r2.0<1;0>:f       r45.7<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r34.0<1;0>:f      r38.0<1;0>:f      r49.6<0>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r14.0<1;0>:f      r38.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r46.0<1;0>:f      r38.0<1;0>:f      r13.6<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r47.0<1;0>:f      r38.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r21.0<1>:f    r50.0<1;0>:f      r38.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    r51.0<1;0>:f      r38.0<1;0>:f      r53.6<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r54.0<1;0>:f      r38.0<1;0>:f      r56.6<0>:f       {Compacted}
(W)     or (1|M0)                r7.2<1>:d     r5.0<0;1,0>:d     96:w               {Compacted}
        mul (8|M0)               r42.0<1>:f    r107.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r3.0<1>:f     r35.0<1;0>:f      acc3.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r36.0<1;0>:f      acc0.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r37.0<1;0>:f      acc1.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r8.0<1;0>:f       acc2.0<1;0>:f     r55.0<1>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r15.0<1;0>:f      r72.0<1;0>:f      r55.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r9.0<1;0>:f       r73.0<1;0>:f      r55.0<1>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r10.0<1;0>:f      r76.0<1;0>:f      r55.0<1>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r11.0<1;0>:f      r77.0<1;0>:f      r55.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r19.0<1;0>:f      r39.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r26.0<1;0>:f      r39.0<1;0>:f      r49.7<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r22.0<1;0>:f      r39.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r17.0<1;0>:f      r39.0<1;0>:f      r13.7<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r20.0<1;0>:f      r39.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r21.0<1;0>:f      r39.0<1;0>:f      r52.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r23.0<1;0>:f      r39.0<1;0>:f      r53.7<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r24.0<1;0>:f      r39.0<1;0>:f      r56.7<0>:f       {Compacted}
(W)     add (1|M0)               r7.3<1>:d     r7.2<0;1,0>:d     r103.0<0;1,0>:d  {I@1}
(W)     add (1|M0)               r7.4<1>:d     r7.2<0;1,0>:d     r101.0<0;1,0>:d 
(W)     add (1|M0)               r7.5<1>:d     r7.2<0;1,0>:d     r100.0<0;1,0>:d 
        mad (8|M0)               r8.0<1>:f     r3.0<1;0>:f       acc3.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r2.0<1;0>:f       acc0.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r4.0<1;0>:f       acc1.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r25.0<1;0>:f      acc2.0<1;0>:f     r42.0<1>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r27.0<1;0>:f      r36.0<1;0>:f      r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r18.0<1>:f    r28.0<1;0>:f      r37.0<1;0>:f      r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r12.0<1>:f    r14.0<1;0>:f      r57.0<1;0>:f      r42.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r13.0<1>:f    r29.0<1;0>:f      r60.0<1;0>:f      r42.0<1>:f       {Compacted,F@7}
(W)     add (1|M0)               r3.0<1>:d     r7.2<0;1,0>:d     r99.0<0;1,0>:d   {Compacted,F@7}
(W)     add (1|M0)               r2.0<1>:d     r7.2<0;1,0>:d     r98.0<0;1,0>:d   {Compacted,F@7}
(W)     add (1|M0)               r2.1<1>:d     r7.2<0;1,0>:d     r89.0<0;1,0>:d  
(W)     add (1|M0)               r2.2<1>:d     r7.2<0;1,0>:d     r83.0<0;1,0>:d  
(W)     add (1|M0)               r2.3<1>:d     r7.2<0;1,0>:d     r102.0<0;1,0>:d 
(W)     shl (1|M0)               r2.4<1>:d     r7.3<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.5<1>:d     r7.4<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.6<1>:d     r7.5<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r2.7<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,A@6}
(W)     shl (1|M0)               r4.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted,I@7}
(W)     shl (1|M0)               r4.2<1>:d     r2.2<0;1,0>:d     2:w               {I@7}
(W)     shl (1|M0)               r4.3<1>:d     r2.3<0;1,0>:d     2:w               {Compacted,I@7}
(W)     add (1|M0)               r5.0<1>:d     r2.4<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r14.0<1>:d    r2.5<0;1,0>:d     r5.7<0;1,0>:d    {A@2}
(W)     add (1|M0)               r16.0<1>:d    r2.6<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r17.0<1>:d    r2.7<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r19.0<1>:d    r4.0<0;1,0>:d     r5.7<0;1,0>:d    {Compacted,I@7}
(W)     add (1|M0)               r20.0<1>:d    r4.1<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r21.0<1>:d    r4.2<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     add (1|M0)               r3.0<1>:d     r4.3<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     send.ugm (1|M0)          r24      r5      null:0  a0.0        0x2210C500           {ExBSO,A@7,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r14     null:0  a0.0        0x2210C500           {ExBSO,A@7,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r28      r16     null:0  a0.0        0x2210C500           {ExBSO,A@6,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r17     null:0  a0.0        0x2210C500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r32      r19     null:0  a0.0        0x2210C500           {ExBSO,A@4,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r33      r20     null:0  a0.0        0x2210C500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r21     null:0  a0.0        0x2210C500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r3      null:0  a0.0        0x2210C500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        add (8|M0)               r22.0<1>:d    r64.0<1;1,0>:d    1616928864:d              
        add (8|M0)               r68.0<1>:d    r68.0<1;1,0>:d    1616928864:d              
        xor (8|M0)               r2.0<2>:b     r22.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r26.0<2>:b    r22.1<4;1,0>:b    -128:w              
        mov (8|M0)               r4.0<4>:ub    r2.0<2;1,0>:ub                   {I@2}
        xor (8|M0)               r27.0<2>:b    r22.2<4;1,0>:b    -128:w              
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r14.0<4>:ub   r26.0<2;1,0>:ub                  {I@3}
        mov (8|M0)               r42.0<1>:f    r4.0<4;1,0>:b                    {I@3}
        xor (8|M0)               r5.0<2>:b     r22.3<4;1,0>:b    -128:w               {$3.src}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r17.0<4>:ub   r27.0<2;1,0>:ub                  {I@3}
        mov (8|M0)               r43.0<1>:f    r14.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r23.0<1>:d    r68.0<1;1,0>:d                  
        xor (8|M0)               r30.0<2>:b    r68.0<4;1,0>:b    -128:w              
        mov (8|M0)               r27.0<4>:ub   r5.0<2;1,0>:ub                   {I@4}
        mov (8|M0)               r14.0<1>:f    r17.0<4;1,0>:b                   {I@4}
        xor (8|M0)               r44.0<2>:b    r23.1<4;1,0>:b    -128:w               {I@3}
        mov (8|M0)               r50.0<1>:f    r27.0<4;1,0>:b                   {I@2}
        xor (8|M0)               r5.0<2>:b     r23.2<4;1,0>:b    -128:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.1<0;1,0>:ud   0x3:uw             
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   r83.3<0;0>:f      r42.0<1;0>:f      r24.0<0>:f       {Compacted,F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r24.1<0>:f       {Compacted,F@4}
        mov (8|M0)               r16.0<4>:ub   r30.0<2;1,0>:ub                  {$5.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r24.2<0>:f       {Compacted,F@4}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r50.0<1;0>:f      r24.3<0>:f       {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   r83.3<0;0>:f      r42.0<1;0>:f      r25.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   r83.3<0;0>:f      r42.0<1;0>:f      r28.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   r83.3<0;0>:f      r42.0<1;0>:f      r29.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   r83.3<0;0>:f      r42.0<1;0>:f      r32.0<0>:f       {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$9.src}
        mad (8|M0)               r21.0<1>:f    r83.3<0;0>:f      r42.0<1;0>:f      r33.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r4.0<1>:f     r83.3<0;0>:f      r42.0<1;0>:f      r36.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               r26.0<1>:f    r83.3<0;0>:f      r42.0<1;0>:f      r37.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r25.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r28.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r21.0<1;0>:f      r43.0<1;0>:f      r33.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r41.0<1>:f    r4.0<1;0>:f       r43.0<1;0>:f      r36.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r26.0<1;0>:f      r43.0<1;0>:f      r37.1<0>:f       {Compacted,F@7}
        mov (8|M0)               r43.0<1>:f    r16.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r14.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r14.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r40.0<1;0>:f      r14.0<1;0>:f      r33.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r41.0<1;0>:f      r14.0<1;0>:f      r36.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r4.0<1>:f     r42.0<1;0>:f      r14.0<1;0>:f      r37.2<0>:f       {Compacted,F@7}
        mov (8|M0)               r19.0<4>:ub   r44.0<2;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r25.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r50.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r50.0<1;0>:f      r29.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r50.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r2.0<1;0>:f       r50.0<1;0>:f      r33.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r35.0<1>:f    r21.0<1;0>:f      r50.0<1;0>:f      r36.3<0>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    r4.0<1;0>:f       r50.0<1;0>:f      r37.3<0>:f       {Compacted,F@7}
        mov (8|M0)               r16.0<4>:ub   r5.0<2;1,0>:ub                  
        xor (8|M0)               r14.0<2>:b    r23.3<4;1,0>:b    -128:w              
        mad (8|M0)               r39.0<1>:f    r17.0<1;0>:f      r43.0<1;0>:f      r24.4<0>:f       {Compacted}
        mov (8|M0)               r47.0<1>:f    r19.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r40.0<1>:f    acc0.0<1;0>:f     r43.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     r43.0<1;0>:f      r28.4<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     acc2.0<1;0>:f     r43.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    acc3.0<1;0>:f     r43.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r34.0<1;0>:f      r43.0<1;0>:f      r33.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r2.0<1>:f     r35.0<1;0>:f      r43.0<1;0>:f      r36.4<0>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r38.0<1;0>:f      r43.0<1;0>:f      r37.4<0>:f       {Compacted,F@7}
        shr (8|M0)               r4.0<1>:ud    r96.0<1;1,0>:ud   r7.1<0;1,0>:d   
        mov (8|M0)               r46.0<1>:f    r16.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r17.0<4>:ub   r14.0<2;1,0>:ub                  {A@2}
        mad (8|M0)               acc0.0<1>:f   r39.0<1;0>:f      r47.0<1;0>:f      r24.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r40.0<1;0>:f      r47.0<1;0>:f      r25.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r41.0<1;0>:f      r47.0<1;0>:f      r28.5<0>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r3.0<1;0>:f       r47.0<1;0>:f      r29.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r27.0<1>:f    r42.0<1;0>:f      r47.0<1;0>:f      r32.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r20.0<1;0>:f      r47.0<1;0>:f      r33.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r2.0<1;0>:f       r47.0<1;0>:f      r36.5<0>:f       {Compacted,F@7}
        mad (8|M0)               r34.0<1>:f    r21.0<1;0>:f      r47.0<1;0>:f      r37.5<0>:f       {Compacted,F@7}
        mov (8|M0)               r35.0<1>:f    r4.0<4;1,0>:b                    {I@2}
        mov (8|M0)               r43.0<1>:f    r17.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r24.6<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r46.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r28.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r29.6<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r27.0<1;0>:f      r46.0<1;0>:f      r32.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r3.0<1>:f     r30.0<1;0>:f      r46.0<1;0>:f      r33.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r31.0<1;0>:f      r46.0<1;0>:f      r36.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r34.0<1;0>:f      r46.0<1;0>:f      r37.6<0>:f       {Compacted,F@7}
        mul (8|M0)               r2.0<1>:f     r107.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r43.0<1;0>:f      r24.7<0>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r43.0<1;0>:f      r25.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r43.0<1;0>:f      r28.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r43.0<1;0>:f      r29.7<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r50.0<1;0>:f      r43.0<1;0>:f      r32.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r3.0<1;0>:f       r43.0<1;0>:f      r33.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r45.0<1>:f    r51.0<1;0>:f      r43.0<1;0>:f      r36.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r52.0<1>:f    r20.0<1;0>:f      r43.0<1;0>:f      r37.7<0>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r8.0<1;0>:f       acc0.0<1;0>:f     r2.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r9.0<1;0>:f       acc1.0<1;0>:f     r2.0<1>:f        {Compacted}
        mad (8|M0)               r113.0<1>:f   r10.0<1;0>:f      acc2.0<1;0>:f     r2.0<1>:f        {Compacted}
        mad (8|M0)               r114.0<1>:f   r11.0<1;0>:f      acc3.0<1;0>:f     r2.0<1>:f        {Compacted}
        mad (8|M0)               r115.0<1>:f   r15.0<1;0>:f      r41.0<1;0>:f      r2.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r116.0<1>:f   r18.0<1;0>:f      r44.0<1;0>:f      r2.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r117.0<1>:f   r12.0<1;0>:f      r45.0<1;0>:f      r2.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r118.0<1>:f   r13.0<1;0>:f      r52.0<1;0>:f      r2.0<1>:f        {Compacted,F@7}
(~f1.0) goto (8|M0)                          L8272                  L8272                
L8248:
(W)     add (1|M0)               r83.1<1>:d    r83.1<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L1368                                
L8272:
        join (8|M0)                          L8352                                
L8288:
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r83.4<0;1,0>:d    0:w              
(~f0.1) goto (8|M0)                          L8352                  L8352                
L8320:
(W)     add (1|M0)               r83.4<1>:d    r83.4<0;1,0>:d    1:w              
(W)     jmpi                                 L1184                                
L8352:
        join (8|M0)                          L8368                                
L8368:
(W)     shl (1|M0)               r2.0<1>:d     r89.4<0;1,0>:d    7:w               {Compacted,F@1}
        shl (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r8.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       512:w              
        send.slm (8|M0)          null     r3      r111:1  0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r9.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       1024:w              
        add3 (8|M0)              r10.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       1536:w              
        add3 (8|M0)              r11.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2048:w              
        add3 (8|M0)              r12.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2560:w              
        add3 (8|M0)              r13.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       3072:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       3584:w               {$11.src}
        send.slm (8|M0)          null     r8      r112:1  0x0            0x02000504           {A@7,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r9      r113:1  0x0            0x02000504           {A@6,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r10     r114:1  0x0            0x02000504           {A@5,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r115:1  0x0            0x02000504           {A@4,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r116:1  0x0            0x02000504           {A@3,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r117:1  0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r118:1  0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r8       r97     null:0  0x0            0x0210001F           {$3} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r14.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r14.10<1>:ub  r97.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$3.dst}
(W)     send.gtwy (1|M0)         null     r14     null:0  0x0            0x02000004           {A@2,$4} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r126.0<1>:d   r1.0<1;1,0>:uw                  
        shr (8|M0)               r124.0<1>:ud  r126.0<1;1,0>:ud  5:w               {I@1}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r124.0<1;1,0>:ud  r89.5<0;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L14144                  L14144                
L8792:
        add (8|M0)               r2.0<1>:d     r89.3<0;1,0>:d    r124.0<1;1,0>:d  {Compacted}
        and (8|M0)               r123.0<1>:d   r126.0<1;1,0>:d   31:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r39.1<1>:d    r89.6<0;1,0>:d    7:w              
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r3.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r8.0<1;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r38.0<1>:d    r123.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,$13.src}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted,$14.src}
(W)     add (1|M0)               r39.0<1>:d    r6.1<0;1,0>:d     r39.1<0;1,0>:d  
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        shl (8|M0)               r3.0<1>:d     r124.0<1;1,0>:d   9:w               {Compacted}
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,$15.src}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted,I@3}
        or (8|M0)                r19.0<1>:d    r3.0<1;1,0>:d     r38.0<1;1,0>:d   {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r14      r11     null:0  a0.0        0x22403500           {ExBSO,A@4,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r13      r8      null:0  a0.2        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r11      r19     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r8.0<1>:d     r19.0<1;1,0>:d    128:w               {Compacted,$6.src}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        or (8|M0)                acc2.0<1>:d   r89.7<0;1,0>:d    r123.0<1;1,0>:d 
        mach (8|M0)              r9.0<1>:d     r9.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r23      r8      null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r24.0<1>:d    r19.0<1;1,0>:d    256:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        add (8|M0)               r18.0<1>:d    r5.5<0;1,0>:d     acc2.0<1;1,0>:d 
        add (8|M0)               r9.0<1>:d     r123.0<1;1,0>:d   r9.0<1;1,0>:d    {Compacted,I@4}
        send.slm (8|M0)          r26      r24     null:0  0x0            0x02100500           {A@4,$9} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        shl (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@4}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r27.0<1>:d    r19.0<1;1,0>:d    384:w               {Compacted}
        send.ugm (8|M0)          r37      r18     null:0  a0.0        0x22100500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     shl (1|M0)               r5.0<1>:d     r5.5<0;1,0>:d     3:w               {Compacted}
        shl (8|M0)               r125.0<1>:d   acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted,I@6}
        add (8|M0)               r10.0<1>:d    r123.0<1;1,0>:d   r10.0<1;1,0>:d   {Compacted,I@6}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        send.slm (8|M0)          r30      r27     null:0  0x0            0x02100500           {A@6,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r22      r9      null:0  a0.2        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r89.1<1>:f    0xBF317200:f                              
        add (8|M0)               r3.0<1>:d     r5.0<0;1,0>:d     r125.0<1;1,0>:d  {Compacted}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@3}
        rndz (8|M0)              r28.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        send.ugm (8|M0)          r36      r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r20      r4      null:0  a0.2        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               r89.0<1>:f    0xB5BFBE8E:f                              
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r39.0<0;1,0>:d   {Compacted,I@1}
        mad (8|M0)               r34.0<1>:f    -r11.0<1;0>:f     r28.0<1;0>:f      r89.1<0>:f       {Compacted,F@3}
        rndz (8|M0)              r8.0<1>:f     acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        mad (8|M0)               acc2.0<1>:d   acc2.0<1;0>:d     r5.5<0;0>:d       3:w              
        send.ugm (8|M0)          r21      r125    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r25      r10     null:0  a0.2        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mad (8|M0)               acc1.0<1>:f   -r23.0<1;0>:f     r8.0<1;0>:f       r89.1<0>:f       {Compacted,F@2}
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,$0.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$14.src}
        mad (8|M0)               acc0.0<1>:f   r34.0<1;0>:f      r28.0<1;0>:f      r89.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r35      r4      null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r8.0<1;0>:f       r89.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r26.0<1;0>:f     r12.0<1;0>:f      r89.1<0>:f       {Compacted,F@3}
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$1.src}
        math.exp (8|M0)          r29.0<1>:f    r28.0<1;1,0>:f                   {$3}
        mul (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f               {$10.src}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r89.0<0>:f       {Compacted}
        rndz (8|M0)              r24.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        math.exp (8|M0)          r31.0<1>:f    r10.0<1;1,0>:f                   {@4,$4}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r11.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r32.0<1>:f    r8.0<1;1,0>:f                    {$7}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f               {$12.src}
        sync.nop                             null                             {Compacted,$13.src}
        math.exp (8|M0)          r3.0<1>:f     r18.0<1;1,0>:f                   {@5,$8}
        mad (8|M0)               acc0.0<1>:f   -r30.0<1;0>:f     r24.0<1;0>:f      r89.1<0>:f       {Compacted,F@3}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r11.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r19.0<1>:f    r12.0<1;1,0>:f                   {$9}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$2.src}
        math.exp (8|M0)          r4.0<1>:f     r9.0<1;1,0>:f                    {@5,$11}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r89.0<0>:f       {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(f0.0)  mov (8|M0)               r29.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r10.0<1>:f    r24.0<1;1,0>:f                   {$0}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r33.0<1;1,0>:f                   {@5,$3}
(~f1.1) sel (8|M0)               r9.0<1>:f     r29.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r32.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r30.0<1;1,0>:f    105.0:f              
(~f0.0) sel (8|M0)               r3.0<1>:f     r32.0<1;1,0>:f    inf:f               {F@4}
(f0.1)  mov (8|M0)               r19.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$0.dst}
        and (8|M0)    (eq)f0.0   r11.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@3}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r30.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r4.0<1>:f     r19.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r3.0<1;1,0>:d     2139095040:d               {F@1}
        add (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r10.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
(W)     mov (1|M0)               r5.1<1>:hf    0x1:hf                             
(W)     mov (1|M0)               r5.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f0.1) sel (8|M0)               r8.0<1>:f     r10.0<1;1,0>:f    inf:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud              {A@1}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r24.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r5.0<0;1,0>:uw                   {I@4}
(f0.0)  sel (8|M0)               r18.0<1>:f    r5.1<0;1,0>:f     1.0:f               {F@1}
(f0.1)  mov (8|M0)               r18.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r12.0<1;1,0>:d    0:w               {F@1}
(f1.1)  sel (8|M0)               r19.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r10.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f1.1   r23.0<1>:d    r4.0<1;1,0>:d     2139095040:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r3.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r5.4<1>:uw    f0.1<0;1,0>:uw                  
(f0.1)  sel (8|M0)               r11.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   r26.0<1>:d    r8.0<1;1,0>:d     2139095040:d              
(f1.0)  mov (8|M0)               r10.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r27.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r7.2<1>:uw    f0.1<0;1,0>:uw                  
        and (8|M0)    (eq)f0.0   null<1>:d     r4.0<1;1,0>:d     8388607:d              
(f1.1)  sel (8|M0)               r29.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.0)  mov (8|M0)               r29.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r7.2<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r23.0<1;1,0>:d    0:w              
(f0.0)  sel (8|M0)               r31.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r8.0<1;1,0>:d     8388607:d              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$5.dst}
(f1.0)  sel (8|M0)               r13.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(W)     mov (1|M0)               f1.0<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r11.0<1;1,0>:uw   r27.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r30.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r26.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.4<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r5.0<0;1,0>:uw                   {I@3}
        or (8|M0)     (ne)f1.1   null<1>:uw    r19.0<1;1,0>:uw   r24.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f0.0   null<1>:d     r26.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r5.5<1>:uw    f0.1<0;1,0>:uw                  
(f1.0)  sel (8|M0)               r26.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r5.5<0;1,0>:uw                   {I@2}
        mul (8|M0)               r28.0<1>:f    r9.0<1;1,0>:f     r18.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r30.0<1;1,0>:uw   r31.0<1;1,0>:uw 
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r24.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r32.0<1>:f    r3.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted,$15.dst}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {@4,$4}
(f1.0)  mov (8|M0)               r13.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r24.0<1;1,0>:uw   r26.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.0<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        mul (8|M0)               r33.0<1>:f    r4.0<1;1,0>:f     r29.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {$5}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$12.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f   
        mul (8|M0)               acc3.0<1>:f   r25.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r20.0<1>:f    r8.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r33.0<1>:f    r33.0<1;1,0>:f                   {@7,$6}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {I@3}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    acc1.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@6,$7}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r4.0<1;1,0>:f    {I@2}
(f1.1)  mov (8|M0)               r28.0<1>:f    1.0:f                              
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    acc2.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc3.0<1;1,0>:f   r8.0<1;1,0>:f    {I@1}
        add (8|M0)               r18.0<1>:f    r28.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.0)  mov (8|M0)               r32.0<1>:f    1.0:f                              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,F@4}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    acc3.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r33.0<1>:f    r33.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@3}
        mach (8|M0)              r12.0<1>:d    r2.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(f0.1)  mov (8|M0)               r33.0<1>:f    1.0:f                              
        add (8|M0)               r127.0<1>:d   r124.0<1;1,0>:d   4:w               {Compacted}
        mul (8|M0)               r20.0<1>:f    acc2.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r12.0<1;1,0>:d   {I@2}
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,F@2}
(f0.0)  mov (8|M0)               r20.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r127.0<1;1,0>:ud  r89.5<0;1,0>:ud  {I@3}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r12.0<1>:d    r12.0<1;0>:d      r6.2<0;0>:d       r39.1<0>:d      
        mul (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        send.ugm (8|M0)          null     r12     r20:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L14144                  L14144                
L11624:
        add3 (8|M0)              r2.0<1>:d     r89.3<0;0>:d      r124.0<1;0>:d     4:w              
        shl (8|M0)               r12.0<1>:d    r127.0<1;1,0>:d   9:w               {Compacted,$8.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.2<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r8.0<1>:d     r3.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r8.0<1;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r17.0<1>:d    r12.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted,I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r4.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        send.slm (8|M0)          r22      r17     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        send.ugm (8|M0)          r3       r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mach (8|M0)              r4.0<1>:d     r4.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        or (8|M0)                r8.0<1>:d     r17.0<1;1,0>:d    128:w               {Compacted,$10.src}
        send.ugm (8|M0)          r13      r11     null:0  a0.0        0x22403500           {ExBSO,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r11      r8      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r21.0<1>:d    r17.0<1;1,0>:d    256:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   r4.0<1;1,0>:d    {Compacted}
        mach (8|M0)              r9.0<1>:d     r9.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r23      r21     null:0  0x0            0x02100500           {A@4,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r9.0<1>:d     r123.0<1;1,0>:d   r9.0<1;1,0>:d    {Compacted,I@2}
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted,I@2}
        mul (8|M0)               r24.0<1>:f    r22.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        send.ugm (8|M0)          r18      r4      null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mul (8|M0)               acc0.0<1>:d   r10.0<1;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        or (8|M0)                r4.0<1>:d     r17.0<1;1,0>:d    384:w               {Compacted,$14.src}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
        rndz (8|M0)              r25.0<1>:f    r24.0<1;1,0>:f                   {Compacted,F@2}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     r39.0<0;1,0>:d   {Compacted,I@4}
        mach (8|M0)              r10.0<1>:d    r10.0<1;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.slm (8|M0)          r26      r4      null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r20      r9      null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        rndz (8|M0)              r28.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r22.0<1;0>:f     r25.0<1;0>:f      r89.1<0>:f       {Compacted,A@1}
        add (8|M0)               r10.0<1>:d    r123.0<1;1,0>:d   r10.0<1;1,0>:d   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        send.ugm (8|M0)          r19      r125    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:f   -r11.0<1;0>:f     r28.0<1;0>:f      r89.1<0>:f       {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r89.0<0>:f       {Compacted}
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        rndz (8|M0)              r8.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r89.0<0>:f       {Compacted}
        mul (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    r39.0<0;1,0>:d   {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   -r23.0<1;0>:f     r8.0<1;0>:f       r89.1<0>:f       {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r12      r10     null:0  a0.2        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        math.exp (8|M0)          r21.0<1>:f    r25.0<1;1,0>:f                   {$3}
        mul (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r24.0<1>:f    r29.0<1;1,0>:f                   {@3,$4}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    -1.442695e+00:f               {$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r89.0<0>:f       {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r32.0<1>:f    r28.0<1;1,0>:f                   {$5}
        rndz (8|M0)              r4.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$0.src}
        math.exp (8|M0)          r9.0<1>:f     r17.0<1;1,0>:f                   {@5,$6}
        mul (8|M0)               r27.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r11.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r34.0<1>:f    r8.0<1;1,0>:f                    {$7}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   -r26.0<1;0>:f     r4.0<1;0>:f       r89.1<0>:f       {Compacted,F@5}
        sync.nop                             null                             {Compacted,$2.src}
        math.exp (8|M0)          r10.0<1>:f    r27.0<1;1,0>:f                   {@5,$8}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r23.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$5.dst}
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r4.0<1;0>:f       r89.0<0>:f       {Compacted}
(f1.0)  mov (8|M0)               r21.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r11.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r8.0<1>:f     r21.0<1;1,0>:f    inf:f               {F@5}
(f0.0)  mov (8|M0)               r32.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r23.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r25.0<1>:f    r4.0<1;1,0>:f                    {$9}
        add (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r28.0<1>:f    r33.0<1;1,0>:f                   {@5,$12}
        sync.nop                             null                             {Compacted,$9.src}
(~f1.0) sel (8|M0)               r4.0<1>:f     r32.0<1;1,0>:f    inf:f               {F@3}
(f1.1)  mov (8|M0)               r34.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r26.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.0   r9.0<1>:d     r8.0<1;1,0>:d     2139095040:d               {F@3}
(~f0.1) sel (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f0.1   r11.0<1>:d    r4.0<1;1,0>:d     2139095040:d               {F@1}
(W)     mov (1|M0)               r5.1<1>:f     0x4F800000:f                               {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,$9.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r26.0<1;1,0>:f    -105.0:f              
(f1.0)  sel (8|M0)               r21.0<1>:f    r5.1<0;1,0>:f     1.0:f               {F@3}
        add (8|M0)               r25.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r9.0<1;1,0>:ud    0x64000000:ud              {A@2}
(f0.0)  mov (8|M0)               r25.0<1>:f    1.0:f                              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     0:w               {Compacted,F@1}
(~f1.1) sel (8|M0)               r17.0<1>:f    r25.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f1.1<1>:uw    r5.0<0;1,0>:uw                   {A@1}
(W)     mov (1|M0)               r5.1<1>:hf    0x1:hf                             
        and (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     8388607:d              
(f1.0)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r11.0<1;1,0>:d    0:w               {F@1}
(f0.0)  sel (8|M0)               r22.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r25.0<1>:f    r5.1<0;1,0>:f     1.0:f              
        and (8|M0)    (eq)f0.0   r23.0<1>:d    r10.0<1;1,0>:d    2139095040:d              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r11.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.1)  sel (8|M0)               r24.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.4<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r9.0<1>:uw    r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r4.0<1;1,0>:d     8388607:d              
        and (8|M0)    (eq)f1.0   r26.0<1>:d    r17.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r25.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r23.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r27.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r7.2<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r29.0<1>:f    r5.1<0;1,0>:f     1.0:f              
(f1.1)  mov (8|M0)               r29.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r7.2<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r23.0<1;1,0>:d    0:w              
(f0.1)  sel (8|M0)               r31.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r17.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f0.0   null<1>:uw    r22.0<1;1,0>:uw   r24.0<1;1,0>:uw 
(f1.1)  sel (8|M0)               r22.0<1>:f    r5.1<0;1,0>:f     1.0:f               {I@1}
(W)     mov (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r9.0<1;1,0>:uw    r27.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r30.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               r5.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r26.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r5.4<1>:uw    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r5.0<0;1,0>:uw                   {I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r13.0<1;1,0>:f   {Compacted,$10.dst}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r26.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted,F@1}
(f1.1)  sel (8|M0)               r26.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r3.0<0;1,0>:uw                   {I@2}
        mul (8|M0)               r28.0<1>:f    r8.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r30.0<1;1,0>:uw   r31.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r33.0<1>:uw   r5.1<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r32.0<1>:f    r4.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {@4,$13}
(f1.1)  mov (8|M0)               r22.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r33.0<1;1,0>:uw   r26.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r5.4<0;1,0>:uw                   {F@1}
        mul (8|M0)               r34.0<1>:f    r10.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r32.0<1>:f    r32.0<1;1,0>:f                   {$14}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r20.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$0.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r8.0<1;1,0>:f   
        mul (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r18.0<1>:f    r17.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r34.0<1>:f    r34.0<1;1,0>:f                   {@7,$15}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r4.0<1;1,0>:f    {I@3}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    acc1.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r21.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r18.0<1>:f    r18.0<1;1,0>:f                   {@6,$0}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r10.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r28.0<1>:f    1.0:f                              
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    acc2.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc3.0<1;1,0>:f   r17.0<1;1,0>:f   {I@1}
        add (8|M0)               r20.0<1>:f    r28.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r32.0<1>:f    1.0:f                              
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,F@4}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    acc3.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r20.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@3}
        mach (8|M0)              r9.0<1>:d     r2.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r34.0<1>:f    1.0:f                              
        mul (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:d   r123.0<1;1,0>:d   r9.0<1;1,0>:d    {I@1}
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,F@2}
(f0.1)  mov (8|M0)               r18.0<1>:f    1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,A@1}
        add3 (8|M0)              r9.0<1>:d     r9.0<1;0>:d       r6.2<0;0>:d       r39.1<0>:d      
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        send.ugm (8|M0)          null     r9      r18:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14144:
        join (8|M0)                          L14160                                
L14160:
(W)     mov (8|M0)               r127.0<1>:f   r97.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14184:
(W)     mov (16|M0)              null<1>:ud    0x1D30012D:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1181081B:ud                             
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
