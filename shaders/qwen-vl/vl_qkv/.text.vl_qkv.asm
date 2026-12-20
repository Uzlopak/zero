L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r42.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r43.0<1>:d    r42.6<0;1,0>:d                   {A@1}
(W)     mov (8|M0)               r44.0<1>:w    0x76543210:v                              
(W)     shl (1|M0)               r43.1<1>:d    r43.0<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r42.1<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r42.8<0;1,0>:ub   3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r43.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@3}
        add3 (8|M0)              r46.0<1>:d    r2.5<0;0>:d       r44.0<1;0>:uw     r4.0<0>:d        {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r46.0<1;1,0>:ud   0xD80:uw              {I@1}
(~f0.0) goto (8|M0)                          L9992                  L9992                
L232:
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
        shl (8|M0)               r3.0<1>:w     r44.0<1;1,0>:w    1:w              
(W)     add (1|M0)               r44.4<1>:d    r43.1<0;1,0>:d    24:w              
(W)     add (1|M0)               r44.5<1>:d    r43.1<0;1,0>:d    1:w              
(W)     add (1|M0)               r44.6<1>:d    r43.1<0;1,0>:d    2:w              
(W)     add (1|M0)               r44.7<1>:d    r43.1<0;1,0>:d    3:w              
(W)     add (1|M0)               r48.0<1>:d    r43.1<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r48.1<1>:d    r43.1<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r48.2<1>:d    r43.1<0;1,0>:d    6:w              
(W)     add (1|M0)               r48.3<1>:d    r43.1<0;1,0>:d    7:w              
(W)     add (1|M0)               r48.4<1>:d    r43.1<0;1,0>:d    8:w              
(W)     add (1|M0)               r48.5<1>:d    r43.1<0;1,0>:d    9:w              
(W)     add (1|M0)               r48.6<1>:d    r43.1<0;1,0>:d    10:w              
(W)     add (1|M0)               r48.7<1>:d    r43.1<0;1,0>:d    11:w              
(W)     add (1|M0)               r49.0<1>:d    r43.1<0;1,0>:d    12:w               {Compacted}
(W)     add (1|M0)               r49.1<1>:d    r43.1<0;1,0>:d    13:w               {Compacted}
(W)     add (1|M0)               r49.2<1>:d    r43.1<0;1,0>:d    14:w              
(W)     add (1|M0)               r49.3<1>:d    r43.1<0;1,0>:d    15:w              
(W)     add (1|M0)               r49.4<1>:d    r43.1<0;1,0>:d    16:w              
(W)     add (1|M0)               r49.5<1>:d    r43.1<0;1,0>:d    17:w              
(W)     add (1|M0)               r49.6<1>:d    r43.1<0;1,0>:d    18:w              
(W)     add (1|M0)               r49.7<1>:d    r43.1<0;1,0>:d    19:w              
(W)     add (1|M0)               r52.0<1>:d    r43.1<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r52.1<1>:d    r43.1<0;1,0>:d    21:w               {Compacted}
(W)     add (1|M0)               r52.2<1>:d    r43.1<0;1,0>:d    22:w              
(W)     add (1|M0)               r52.3<1>:d    r43.1<0;1,0>:d    23:w              
(W)     add (1|M0)               r52.4<1>:d    r43.1<0;1,0>:d    25:w              
(W)     add (1|M0)               r52.5<1>:d    r43.1<0;1,0>:d    26:w              
(W)     add (1|M0)               r52.6<1>:d    r43.1<0;1,0>:d    27:w              
(W)     add (1|M0)               r52.7<1>:d    r43.1<0;1,0>:d    28:w              
(W)     add (1|M0)               r53.0<1>:d    r43.1<0;1,0>:d    29:w               {Compacted}
(W)     add (1|M0)               r53.1<1>:d    r43.1<0;1,0>:d    30:w               {Compacted}
(W)     add (1|M0)               r53.2<1>:d    r43.1<0;1,0>:d    31:w              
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
(W)     mov (1|M0)               r53.3<1>:d    0:w                              
(W)     sel (1|M0)    (lt)f0.0   r43.3<1>:ud   r43.1<0;1,0>:ud   r2.5<0;1,0>:ud  
        shl (8|M0)               r45.0<1>:d    r3.0<1;1,0>:uw    2:w              
(W)     sel (1|M0)    (lt)f0.0   r43.2<1>:ud   r44.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.4<1>:ud   r44.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.5<1>:ud   r44.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.6<1>:ud   r44.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.7<1>:ud   r48.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.0<1>:ud   r48.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.1<1>:ud   r48.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.2<1>:ud   r48.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.3<1>:ud   r48.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.4<1>:ud   r48.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.5<1>:ud   r48.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.6<1>:ud   r48.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r47.7<1>:ud   r49.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.0<1>:ud   r49.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.1<1>:ud   r49.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.2<1>:ud   r49.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.3<1>:ud   r49.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.4<1>:ud   r49.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.5<1>:ud   r49.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.6<1>:ud   r49.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r50.7<1>:ud   r52.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.0<1>:ud   r52.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.1<1>:ud   r52.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.2<1>:ud   r52.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.3<1>:ud   r52.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.4<1>:ud   r52.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.5<1>:ud   r52.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.6<1>:ud   r52.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r51.7<1>:ud   r53.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.0<1>:ud   r53.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r54.1<1>:ud   r53.2<0;1,0>:ud   r2.5<0;1,0>:ud  
L1488:
(W)     shl (1|M0)               r4.0<1>:d     r53.3<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r53.3<0;1,0>:d    6:w              
        mad (8|M0)               r3.0<1>:d     r4.0<0;0>:d       r46.0<1;0>:d      2304:w               {I@3}
        add (8|M0)               acc0.0<1>:d   r45.0<1;1,0>:d    r2.5<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r5       r3      null:0  a0.0        0x22804500           {ExBSO,A@2,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.3<0;0>:d      4608:w              
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r43.4<0;0>:d      4608:w               {$1.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r43.5<0;0>:d      4608:w               {$5.src}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.6<0;0>:d      4608:w               {$6.src}
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r43.7<0;0>:d      4608:w               {$7.src}
        send.ugm (8|M0)          r29      r3      null:0  a0.0        0x22201500           {ExBSO,A@3,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.0<0;0>:d      4608:w               {$8.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r53.3<0;1,0>:ud   0x47:uw             
        mov (8|M0)               r18.0<2>:hf   r15.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r17.0<2>:hf   r16.0<1;1,0>:f                  
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.0<2>:hf   r27.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r4.0<2>:hf    r28.0<1;1,0>:f                  
        send.ugm (8|M0)          r27      r26     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r47.1<0;0>:d      4608:w               {$9.src}
        mov (8|M0)               r18.1<2>:uw   r17.0<2;1,0>:uw                 
        mad (8|M0)               r26.0<1>:d    acc0.0<1;0>:d     r47.2<0;0>:d      4608:w               {$10.src}
        mov (8|M0)               r20.0<2>:hf   r29.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r31.0<2>:hf   r30.0<1;1,0>:f                  
        send.ugm (8|M0)          r29      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r19.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r20.1<2>:uw   r31.0<2;1,0>:uw                 
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.3<0;0>:d      4608:w               {$11.src}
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
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r47.6<0;0>:d      4608:w               {$14.src}
        mov (8|M0)               r24.0<2>:hf   r15.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r17.0<2>:hf   r16.0<1;1,0>:f                   {I@4}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r47.4<0;0>:d      4608:w               {F@2}
        mov (8|M0)               r24.1<2>:uw   r17.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r4.0<2>:hf    r28.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r25.0<2>:hf   r27.0<1;1,0>:f                  
        mov (8|M0)               r25.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r47.5<0;0>:d      4608:w              
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        dpas.8x8 (8|M0)          r80:f         r80:f             r5:hf             r18.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r19      r3      null:0  a0.0        0x22201500           {ExBSO,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.0<0;0>:d      4608:w               {$5.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r47.7<0;0>:d      4608:w               {$15.src}
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r14.0<2>:hf   r30.0<1;1,0>:f                   {$14.dst}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r50.1<0;0>:d      4608:w               {$0.src}
        mov (8|M0)               r34.0<2>:hf   r29.0<1;1,0>:f                  
        mov (8|M0)               r34.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.3<0;0>:d      4608:w               {$6.src}
        mov (8|M0)               r35.0<2>:hf   r16.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r26.0<2>:hf   r17.0<1;1,0>:f                  
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r50.2<0;0>:d      4608:w               {$7.src}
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
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r50.6<0;0>:d      4608:w               {$9.src}
        mov (8|M0)               r39.1<2>:uw   r18.0<2;1,0>:uw                 
        mov (8|M0)               r38.0<2>:hf   r16.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r21.0<2>:hf   r17.0<1;1,0>:f                  
        send.ugm (8|M0)          r16      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r38.1<2>:uw   r21.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r14.0<2>:hf   r20.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r40.0<2>:hf   r19.0<1;1,0>:f                  
        mov (8|M0)               r40.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r50.4<0;0>:d      4608:w              
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r26.0<2>:hf   r22.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r50.7<0;0>:d      4608:w               {$11.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r51.1<0;0>:d      4608:w               {$12.src}
        mov (8|M0)               r26.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r41.0<2>:hf   r16.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r21.0<2>:hf   r17.0<1;1,0>:f                  
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r50.5<0;0>:d      4608:w               {F@2}
        mov (8|M0)               r41.1<2>:uw   r21.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r51.0<0;0>:d      4608:w               {$13.src}
        dpas.8x8 (8|M0)          r72:f         r72:f             r5:hf             r34.0:hf         {$4}
        mov (8|M0)               r27.0<2>:hf   r18.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                  
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r29.0<2>:hf   r22.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r51.2<0;0>:d      4608:w               {$14.src}
        mov (8|M0)               r27.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r29.1<2>:uw   r3.0<2;1,0>:uw                  
        mov (8|M0)               r28.0<2>:hf   r20.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r17.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r43.2<0;0>:d      4608:w               {$0.src}
        mov (8|M0)               r28.1<2>:uw   r17.0<2;1,0>:uw                 
        mov (8|M0)               r30.0<2>:hf   r18.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                   {I@4}
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r3.0<2>:hf    r23.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r32.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r32.1<2>:uw   r3.0<2;1,0>:uw                   {A@1}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r51.3<0;0>:d      4608:w              
        mov (8|M0)               r30.1<2>:uw   r15.0<2;1,0>:uw                 
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r51.6<0;0>:d      4608:w               {$6.src}
        mov (8|M0)               r31.0<2>:hf   r20.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r17.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r51.5<0;0>:d      4608:w               {$7.src}
        mov (8|M0)               r31.1<2>:uw   r17.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$5.dst}
        mov (8|M0)               r15.0<2>:hf   r19.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r33.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r33.1<2>:uw   r15.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r51.4<0;0>:d      4608:w              
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r64:f         r64:f             r5:hf             r26.0:hf         {$1}
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r35.0<2>:hf   r22.0<1;1,0>:f                   {$4.src}
        mov (8|M0)               r14.0<2>:hf   r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r51.7<0;0>:d      4608:w               {$8.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r54.1<0;0>:d      4608:w               {$9.src}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r34.0<2>:hf   r20.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r54.0<0;0>:d      4608:w               {$10.src}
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
        dpas.8x8 (8|M0)          r56:f         r56:f             r5:hf             r34.0:hf         {$2}
(~f1.1) goto (8|M0)                          L4384                  L4384                
L4360:
(W)     add (1|M0)               r53.3<1>:d    r53.3<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L1488                                
L4384:
        join (8|M0)                          L9992                                
L4400:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r55.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r43.0<0;1,0>:d    0xB000:uw             
(W)     mach (1|M0)              r5.0<1>:d     r43.0<0;1,0>:d    110592:d               {$2.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.5<0;1,0>:ud   r2.0<0;1,0>:ud  
        or (8|M0)                acc0.0<1>:d   r5.0<0;1,0>:d     r46.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r4.0<1>:f     r80.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L4696                  L4696                
L4584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r44.5<0;0>:d      3456:w              
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     r81.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4696:
        join (8|M0)                          L9992                                
L4712:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r44.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4856                  L4856                
L4744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r44.6<0;0>:d      3456:w              
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     r82.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4856:
        join (8|M0)                          L9992                                
L4872:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5024                  L5024                
L4904:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r44.7<0;0>:d      3456:w              
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r83.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5024:
        join (8|M0)                          L9992                                
L5040:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5200                  L5200                
L5072:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.0<0;0>:d      3456:w              
        sync.allrd                           ($6,$8)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r84.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5200:
        join (8|M0)                          L9992                                
L5216:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5376                  L5376                
L5248:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.1<0;0>:d      3456:w              
        sync.allrd                           ($6,$8,$10)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     r85.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5376:
        join (8|M0)                          L9992                                
L5392:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5552                  L5552                
L5424:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.2<0;0>:d      3456:w              
        sync.allrd                           ($6,$8,$10,$12)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     r86.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5552:
        join (8|M0)                          L9992                                
L5568:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5728                  L5728                
L5600:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.3<0;0>:d      3456:w              
        sync.allrd                           ($6,$8,$10,$12,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     r87.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$15.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5728:
        join (8|M0)                          L9992                                
L5744:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r48.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5912                  L5912                
L5776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.4<0;0>:d      3456:w              
        sync.allrd                           ($5,$6,$8,$10,$12,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5912:
        join (8|M0)                          L9992                                
L5928:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r48.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6096                  L6096                
L5960:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.5<0;0>:d      3456:w              
        sync.allrd                           ($5,$6,$8,$9,$10,$12,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6096:
        join (8|M0)                          L9992                                
L6112:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r48.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6280                  L6280                
L6144:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.6<0;0>:d      3456:w              
        sync.allrd                           ($5,$6,$8,$9,$10,$12,$13,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r74.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6280:
        join (8|M0)                          L9992                                
L6296:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r48.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6464                  L6464                
L6328:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r48.7<0;0>:d      3456:w              
        sync.allrd                           ($5,$6,$7,$8,$9,$10,$12,$13,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r75.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6464:
        join (8|M0)                          L9992                                
L6480:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r49.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6648                  L6648                
L6512:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$5,$6,$7,$8,$9,$10,$12,$13,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6648:
        join (8|M0)                          L9992                                
L6664:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r49.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6824                  L6824                
L6696:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r77.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6824:
        join (8|M0)                          L9992                                
L6840:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r49.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7008                  L7008                
L6872:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$15.src}
        add (8|M0)               r4.0<1>:f     r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7008:
        join (8|M0)                          L9992                                
L7024:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7184                  L7184                
L7056:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.3<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r79.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7184:
        join (8|M0)                          L9992                                
L7200:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r49.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7360                  L7360                
L7232:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7360:
        join (8|M0)                          L9992                                
L7376:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r49.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7536                  L7536                
L7408:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r4.0<1>:f     r65.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7536:
        join (8|M0)                          L9992                                
L7552:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r49.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7712                  L7712                
L7584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     r66.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7712:
        join (8|M0)                          L9992                                
L7728:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r49.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7888                  L7888                
L7760:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r49.7<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7888:
        join (8|M0)                          L9992                                
L7904:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r52.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8064                  L8064                
L7936:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     r68.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8064:
        join (8|M0)                          L9992                                
L8080:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8240                  L8240                
L8112:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r69.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8240:
        join (8|M0)                          L9992                                
L8256:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8416                  L8416                
L8288:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8416:
        join (8|M0)                          L9992                                
L8432:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r52.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8592                  L8592                
L8464:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.3<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r71.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8592:
        join (8|M0)                          L9992                                
L8608:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r44.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8768                  L8768                
L8640:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r44.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8768:
        join (8|M0)                          L9992                                
L8784:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r52.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8944                  L8944                
L8816:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r4.0<1>:f     r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8944:
        join (8|M0)                          L9992                                
L8960:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r52.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L9120                  L9120                
L8992:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9120:
        join (8|M0)                          L9992                                
L9136:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r52.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L9296                  L9296                
L9168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     r59.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9296:
        join (8|M0)                          L9992                                
L9312:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r52.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9472                  L9472                
L9344:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r52.7<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     r60.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9472:
        join (8|M0)                          L9992                                
L9488:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r53.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9648                  L9648                
L9520:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r53.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r61.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9648:
        join (8|M0)                          L9992                                
L9664:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r53.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L9816                  L9816                
L9696:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r53.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9816:
        join (8|M0)                          L9992                                
L9832:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r53.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L9992                  L9992                
L9864:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r46.0<1;0>:d      r53.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          r3       r55     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r63.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9992:
        join (8|M0)                          L10008                                
L10008:
(W)     mov (8|M0)               r127.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10032:
(W)     mov (16|M0)              null<1>:ud    0x4C8AF657:ud                             
(W)     mov (16|M0)              null<1>:ud    0x67739203:ud                             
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
