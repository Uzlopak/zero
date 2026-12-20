L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     shl (1|M0)               r43.4<1>:d    r42.6<0;1,0>:d    5:w               {A@1}
(W)     mov (8|M0)               r43.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r2.3<1>:d     r42.1<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r42.8<0;1,0>:ub   3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r43.4<0;1,0>:ud   r1.6<0;1,0>:ud   {I@4}
        add3 (8|M0)              r46.0<1>:d    r2.3<0;0>:d       r43.0<1;0>:uw     r4.0<0>:d        {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r46.0<1;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9584                  L9584                
L224:
(W)     add (1|M0)               r2.3<1>:d     r1.6<0;1,0>:d     -1:w              
        shl (8|M0)               r3.0<1>:w     r43.0<1;1,0>:w    1:w              
(W)     add (1|M0)               r43.5<1>:d    r43.4<0;1,0>:d    24:w              
(W)     add (1|M0)               r45.0<1>:d    r43.4<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r45.1<1>:d    r43.4<0;1,0>:d    2:w              
(W)     add (1|M0)               r45.2<1>:d    r43.4<0;1,0>:d    3:w              
(W)     add (1|M0)               r45.3<1>:d    r43.4<0;1,0>:d    4:w              
(W)     add (1|M0)               r45.4<1>:d    r43.4<0;1,0>:d    5:w              
(W)     add (1|M0)               r45.5<1>:d    r43.4<0;1,0>:d    6:w              
(W)     add (1|M0)               r45.6<1>:d    r43.4<0;1,0>:d    7:w              
(W)     add (1|M0)               r45.7<1>:d    r43.4<0;1,0>:d    8:w              
(W)     add (1|M0)               r48.0<1>:d    r43.4<0;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r48.1<1>:d    r43.4<0;1,0>:d    10:w              
(W)     add (1|M0)               r48.2<1>:d    r43.4<0;1,0>:d    11:w              
(W)     add (1|M0)               r48.3<1>:d    r43.4<0;1,0>:d    12:w              
(W)     add (1|M0)               r48.4<1>:d    r43.4<0;1,0>:d    13:w              
(W)     add (1|M0)               r48.5<1>:d    r43.4<0;1,0>:d    14:w              
(W)     add (1|M0)               r48.6<1>:d    r43.4<0;1,0>:d    15:w              
(W)     add (1|M0)               r48.7<1>:d    r43.4<0;1,0>:d    16:w              
(W)     add (1|M0)               r49.0<1>:d    r43.4<0;1,0>:d    17:w               {Compacted}
(W)     add (1|M0)               r49.1<1>:d    r43.4<0;1,0>:d    18:w              
(W)     add (1|M0)               r49.2<1>:d    r43.4<0;1,0>:d    19:w              
(W)     add (1|M0)               r49.3<1>:d    r43.4<0;1,0>:d    20:w              
(W)     add (1|M0)               r49.4<1>:d    r43.4<0;1,0>:d    21:w              
(W)     add (1|M0)               r49.5<1>:d    r43.4<0;1,0>:d    22:w              
(W)     add (1|M0)               r49.6<1>:d    r43.4<0;1,0>:d    23:w              
(W)     add (1|M0)               r49.7<1>:d    r43.4<0;1,0>:d    25:w              
(W)     add (1|M0)               r52.0<1>:d    r43.4<0;1,0>:d    26:w               {Compacted}
(W)     add (1|M0)               r52.1<1>:d    r43.4<0;1,0>:d    27:w              
(W)     add (1|M0)               r52.2<1>:d    r43.4<0;1,0>:d    28:w              
(W)     add (1|M0)               r52.3<1>:d    r43.4<0;1,0>:d    29:w              
(W)     add (1|M0)               r52.4<1>:d    r43.4<0;1,0>:d    30:w              
(W)     add (1|M0)               r52.5<1>:d    r43.4<0;1,0>:d    31:w              
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r52.6<1>:d    0:w                              
(W)     sel (1|M0)    (lt)f0.0   r43.7<1>:ud   r43.4<0;1,0>:ud   r2.3<0;1,0>:ud  
        shl (8|M0)               r44.0<1>:d    r3.0<1;1,0>:uw    2:w              
(W)     sel (1|M0)    (lt)f0.0   r43.6<1>:ud   r43.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.0<1>:ud   r45.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.1<1>:ud   r45.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.2<1>:ud   r45.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.3<1>:ud   r45.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.4<1>:ud   r45.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.5<1>:ud   r45.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.6<1>:ud   r45.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.7<1>:ud   r45.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.0<1>:ud   r48.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.1<1>:ud   r48.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.2<1>:ud   r48.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.3<1>:ud   r48.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.4<1>:ud   r48.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.5<1>:ud   r48.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.6<1>:ud   r48.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.7<1>:ud   r48.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.0<1>:ud   r49.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.1<1>:ud   r49.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.2<1>:ud   r49.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.3<1>:ud   r49.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.4<1>:ud   r49.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.5<1>:ud   r49.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.6<1>:ud   r49.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.7<1>:ud   r49.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.0<1>:ud   r52.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.1<1>:ud   r52.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.2<1>:ud   r52.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.3<1>:ud   r52.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.4<1>:ud   r52.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.5<1>:ud   r52.5<0;1,0>:ud   r2.3<0;1,0>:ud  
L1520:
(W)     shl (1|M0)               r4.0<1>:d     r52.6<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.3<1>:d     r52.6<0;1,0>:d    6:w              
        mad (8|M0)               r3.0<1>:d     r4.0<0;0>:d       r46.0<1;0>:d      9216:w               {I@3}
        add (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    r2.3<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r5       r3      null:0  a0.0        0x22804500           {ExBSO,A@2,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.7<0;0>:d      18432:w              
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r47.0<0;0>:d      18432:w               {$1.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.1<0;0>:d      18432:w               {$5.src}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r47.2<0;0>:d      18432:w               {$6.src}
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r47.3<0;0>:d      18432:w               {$7.src}
        send.ugm (8|M0)          r29      r3      null:0  a0.0        0x22201500           {ExBSO,A@3,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.4<0;0>:d      18432:w               {$8.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r52.6<0;1,0>:ud   0x11F:uw             
        mov (8|M0)               r18.0<2>:hf   r15.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r17.0<2>:hf   r16.0<1;1,0>:f                  
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.0<2>:hf   r27.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r4.0<2>:hf    r28.0<1;1,0>:f                  
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r47.5<0;0>:d      18432:w               {$9.src}
        mov (8|M0)               r18.1<2>:uw   r17.0<2;1,0>:uw                 
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r47.6<0;0>:d      18432:w               {$10.src}
        mov (8|M0)               r20.0<2>:hf   r29.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r31.0<2>:hf   r30.0<1;1,0>:f                  
        send.ugm (8|M0)          r29      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r20.1<2>:uw   r31.0<2;1,0>:uw                 
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.7<0;0>:d      18432:w               {$11.src}
        mov (8|M0)               r21.0<2>:hf   r15.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r17.0<2>:hf   r16.0<1;1,0>:f                   {I@5}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r22.0<2>:hf   r27.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r4.0<2>:hf    r28.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r21.1<2>:uw   r17.0<2;1,0>:uw                 
        mov (8|M0)               r22.1<2>:uw   r4.0<2;1,0>:uw                  
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r31.0<2>:hf   r30.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r23.0<2>:hf   r29.0<1;1,0>:f                  
        send.ugm (8|M0)          r29      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r23.1<2>:uw   r31.0<2;1,0>:uw                 
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r50.2<0;0>:d      18432:w               {$14.src}
        mov (8|M0)               r24.0<2>:hf   r15.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r17.0<2>:hf   r16.0<1;1,0>:f                   {I@4}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r50.0<0;0>:d      18432:w               {F@2}
        mov (8|M0)               r24.1<2>:uw   r17.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r4.0<2>:hf    r28.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r25.0<2>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r25.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.1<0;0>:d      18432:w              
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        dpas.8x8 (8|M0)          r80:f         r80:f             r5:hf             r18.0:hf         {$4}
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r19      r3      null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.4<0;0>:d      18432:w               {$5.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r50.3<0;0>:d      18432:w               {$15.src}
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r14.0<2>:hf   r30.0<1;1,0>:f                   {$14.dst}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r50.5<0;0>:d      18432:w               {$0.src}
        mov (8|M0)               r34.0<2>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r34.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.7<0;0>:d      18432:w               {$6.src}
        mov (8|M0)               r35.0<2>:hf   r16.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r26.0<2>:hf   r17.0<1;1,0>:f                  
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r50.6<0;0>:d      18432:w               {$7.src}
        mov (8|M0)               r35.1<2>:uw   r26.0<2;1,0>:uw                 
        mov (8|M0)               r37.0<2>:hf   r19.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r14.0<2>:hf   r20.0<1;1,0>:f                   {I@4}
        send.ugm (8|M0)          r19      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r18.0<2>:hf   r28.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r36.0<2>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r39.0<2>:hf   r22.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r36.1<2>:uw   r18.0<2;1,0>:uw                  {A@2}
        mov (8|M0)               r18.0<2>:hf   r23.0<1;1,0>:f                   {I@1}
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r37.1<2>:uw   r14.0<2;1,0>:uw                 
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r51.2<0;0>:d      18432:w               {$9.src}
        mov (8|M0)               r39.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r38.0<2>:hf   r16.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r21.0<2>:hf   r17.0<1;1,0>:f                  
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r38.1<2>:uw   r21.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r14.0<2>:hf   r20.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r40.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r40.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r51.0<0;0>:d      18432:w              
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r26.0<2>:hf   r22.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r51.3<0;0>:d      18432:w               {$11.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r51.5<0;0>:d      18432:w               {$12.src}
        mov (8|M0)               r26.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r41.0<2>:hf   r16.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r21.0<2>:hf   r17.0<1;1,0>:f                  
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r51.1<0;0>:d      18432:w               {F@2}
        mov (8|M0)               r41.1<2>:uw   r21.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r51.4<0;0>:d      18432:w               {$13.src}
        dpas.8x8 (8|M0)          r72:f         r72:f             r5:hf             r34.0:hf         {$2}
        mov (8|M0)               r27.0<2>:hf   r18.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                  
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r29.0<2>:hf   r22.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r51.6<0;0>:d      18432:w               {$14.src}
        mov (8|M0)               r27.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r29.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r28.0<2>:hf   r20.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r17.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r43.6<0;0>:d      18432:w               {$0.src}
        mov (8|M0)               r28.1<2>:uw   r17.0<2;1,0>:uw                 
        mov (8|M0)               r30.0<2>:hf   r18.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                   {I@4}
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r32.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {A@1}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r51.7<0;0>:d      18432:w              
        mov (8|M0)               r30.1<2>:uw   r15.0<2;1,0>:uw                 
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r54.2<0;0>:d      18432:w               {$6.src}
        mov (8|M0)               r31.0<2>:hf   r20.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r17.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r54.1<0;0>:d      18432:w               {$7.src}
        mov (8|M0)               r31.1<2>:uw   r17.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r33.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r33.1<2>:uw   r15.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r54.0<0;0>:d      18432:w              
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r64:f         r64:f             r5:hf             r26.0:hf         {$1}
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r35.0<2>:hf   r22.0<1;1,0>:f                   {$2.src}
        mov (8|M0)               r14.0<2>:hf   r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r54.3<0;0>:d      18432:w               {$8.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r54.5<0;0>:d      18432:w               {$9.src}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r34.0<2>:hf   r20.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r54.4<0;0>:d      18432:w               {$10.src}
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r36.0<2>:hf   r17.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r19.0<2>:hf   r18.0<1;1,0>:f                  
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r38.0<2>:hf   r22.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r14.0<2>:hf   r23.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r36.1<2>:uw   r19.0<2;1,0>:uw                 
        mov (8|M0)               r38.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r37.0<2>:hf   r20.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                  
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r19.0<2>:hf   r18.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r39.0<2>:hf   r17.0<1;1,0>:f                  
        mov (8|M0)               r39.1<2>:uw   r19.0<2;1,0>:uw                  {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r14.0<2>:hf   r23.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r41.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r41.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r40.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r40.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r56:f         r56:f             r5:hf             r34.0:hf         {$3}
(~f1.1) goto (8|M0)                          L4424                  L4424                
L4392:
(W)     add (1|M0)               r52.6<1>:d    r52.6<0;1,0>:d    1:w              
(W)     jmpi                                 L1520                                
L4424:
        join (8|M0)                          L9584                                
L4440:
(W)     mul (1|M0)               acc0.0<1>:d   r43.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r43.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r45.0<0;1,0>:ud   r1.6<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@3}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r4      r80:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L4656                  L4656                
L4576:
(W)     mul (1|M0)               acc0.0<1>:d   r45.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r45.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r81:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4656:
        join (8|M0)                          L9584                                
L4672:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r45.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4808                  L4808                
L4704:
(W)     mul (1|M0)               acc0.0<1>:d   r45.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r82:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4808:
        join (8|M0)                          L9584                                
L4824:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r45.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4968                  L4968                
L4856:
(W)     mul (1|M0)               acc0.0<1>:d   r45.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r83:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4968:
        join (8|M0)                          L9584                                
L4984:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r45.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5128                  L5128                
L5016:
(W)     mul (1|M0)               acc0.0<1>:d   r45.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r84:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5128:
        join (8|M0)                          L9584                                
L5144:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r45.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5288                  L5288                
L5176:
(W)     mul (1|M0)               acc0.0<1>:d   r45.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r85:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5288:
        join (8|M0)                          L9584                                
L5304:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r45.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5448                  L5448                
L5336:
(W)     mul (1|M0)               acc0.0<1>:d   r45.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r86:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5448:
        join (8|M0)                          L9584                                
L5464:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r45.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5608                  L5608                
L5496:
(W)     mul (1|M0)               acc0.0<1>:d   r45.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r87:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5608:
        join (8|M0)                          L9584                                
L5624:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r45.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5776                  L5776                
L5656:
(W)     mul (1|M0)               acc0.0<1>:d   r45.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r45.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r72:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5776:
        join (8|M0)                          L9584                                
L5792:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5928                  L5928                
L5824:
(W)     mul (1|M0)               acc0.0<1>:d   r48.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r48.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$9,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r73:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5928:
        join (8|M0)                          L9584                                
L5944:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6096                  L6096                
L5976:
(W)     mul (1|M0)               acc0.0<1>:d   r48.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$9,$10,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r74:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6096:
        join (8|M0)                          L9584                                
L6112:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6264                  L6264                
L6144:
(W)     mul (1|M0)               acc0.0<1>:d   r48.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$9,$10,$11,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r75:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6264:
        join (8|M0)                          L9584                                
L6280:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6432                  L6432                
L6312:
(W)     mul (1|M0)               acc0.0<1>:d   r48.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$9,$10,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r76:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6432:
        join (8|M0)                          L9584                                
L6448:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6592                  L6592                
L6480:
(W)     mul (1|M0)               acc0.0<1>:d   r48.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r4      r77:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6592:
        join (8|M0)                          L9584                                
L6608:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6760                  L6760                
L6640:
(W)     mul (1|M0)               acc0.0<1>:d   r48.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r78:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6760:
        join (8|M0)                          L9584                                
L6776:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6928                  L6928                
L6808:
(W)     mul (1|M0)               acc0.0<1>:d   r48.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r79:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6928:
        join (8|M0)                          L9584                                
L6944:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7096                  L7096                
L6976:
(W)     mul (1|M0)               acc0.0<1>:d   r48.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r48.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r64:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7096:
        join (8|M0)                          L9584                                
L7112:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r49.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7248                  L7248                
L7144:
(W)     mul (1|M0)               acc0.0<1>:d   r49.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r49.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r65:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7248:
        join (8|M0)                          L9584                                
L7264:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r49.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7416                  L7416                
L7296:
(W)     mul (1|M0)               acc0.0<1>:d   r49.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r66:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7416:
        join (8|M0)                          L9584                                
L7432:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7584                  L7584                
L7464:
(W)     mul (1|M0)               acc0.0<1>:d   r49.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r67:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7584:
        join (8|M0)                          L9584                                
L7600:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r49.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7752                  L7752                
L7632:
(W)     mul (1|M0)               acc0.0<1>:d   r49.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r68:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7752:
        join (8|M0)                          L9584                                
L7768:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r49.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7920                  L7920                
L7800:
(W)     mul (1|M0)               acc0.0<1>:d   r49.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r69:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7920:
        join (8|M0)                          L9584                                
L7936:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r49.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8088                  L8088                
L7968:
(W)     mul (1|M0)               acc0.0<1>:d   r49.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r70:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8088:
        join (8|M0)                          L9584                                
L8104:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8256                  L8256                
L8136:
(W)     mul (1|M0)               acc0.0<1>:d   r49.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r71:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8256:
        join (8|M0)                          L9584                                
L8272:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r43.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8424                  L8424                
L8304:
(W)     mul (1|M0)               acc0.0<1>:d   r43.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r43.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r56:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8424:
        join (8|M0)                          L9584                                
L8440:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r49.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8592                  L8592                
L8472:
(W)     mul (1|M0)               acc0.0<1>:d   r49.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r49.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r57:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8592:
        join (8|M0)                          L9584                                
L8608:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8744                  L8744                
L8640:
(W)     mul (1|M0)               acc0.0<1>:d   r52.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r52.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r58:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8744:
        join (8|M0)                          L9584                                
L8760:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r52.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8912                  L8912                
L8792:
(W)     mul (1|M0)               acc0.0<1>:d   r52.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r52.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r59:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8912:
        join (8|M0)                          L9584                                
L8928:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r52.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9080                  L9080                
L8960:
(W)     mul (1|M0)               acc0.0<1>:d   r52.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r52.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r60:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9080:
        join (8|M0)                          L9584                                
L9096:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9248                  L9248                
L9128:
(W)     mul (1|M0)               acc0.0<1>:d   r52.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r52.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r61:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9248:
        join (8|M0)                          L9584                                
L9264:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L9416                  L9416                
L9296:
(W)     mul (1|M0)               acc0.0<1>:d   r52.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r52.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r62:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9416:
        join (8|M0)                          L9584                                
L9432:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r52.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L9584                  L9584                
L9464:
(W)     mul (1|M0)               acc0.0<1>:d   r52.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r52.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r63:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9584:
        join (8|M0)                          L9600                                
L9600:
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L9624:
(W)     mov (16|M0)              null<1>:ud    0xE1384FB7:ud                             
(W)     mov (16|M0)              null<1>:ud    0x364780C1:ud                             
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
