L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r80.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r84.1<1>:d    r80.6<0;1,0>:d                   {A@1}
(W)     mov (8|M0)               r5.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r84.0<1>:d    r84.1<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.0<1>:d     r80.1<0;1,0>:d    7:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r80.8<0;1,0>:ub   3:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r84.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@3}
        add3 (8|M0)              r82.0<1>:d    r2.0<0;0>:d       r5.0<1;0>:uw      r4.0<0>:d        {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r82.0<1;1,0>:ud   0x480:uw              {I@1}
(~f0.0) goto (8|M0)                          L15368                  L15368                
L224:
(W)     add (1|M0)               r2.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted}
        shl (8|M0)               r4.0<1>:w     r5.0<1;1,0>:w     1:w              
(W)     add (1|M0)               r83.1<1>:d    r84.0<0;1,0>:d    24:w               {Compacted}
(W)     add (1|M0)               r70.3<1>:d    r84.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r70.1<1>:d    r84.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r69.7<1>:d    r84.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r69.5<1>:d    r84.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r69.3<1>:d    r84.0<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r69.1<1>:d    r84.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r68.7<1>:d    r84.0<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r68.5<1>:d    r84.0<0;1,0>:d    8:w               {Compacted}
(W)     add (1|M0)               r68.3<1>:d    r84.0<0;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r68.1<1>:d    r84.0<0;1,0>:d    10:w               {Compacted}
(W)     add (1|M0)               r43.7<1>:d    r84.0<0;1,0>:d    11:w               {Compacted}
(W)     add (1|M0)               r43.5<1>:d    r84.0<0;1,0>:d    12:w               {Compacted}
(W)     add (1|M0)               r70.6<1>:d    r84.0<0;1,0>:d    13:w               {Compacted}
(W)     add (1|M0)               r70.7<1>:d    r84.0<0;1,0>:d    14:w               {Compacted}
(W)     add (1|M0)               r71.0<1>:d    r84.0<0;1,0>:d    15:w               {Compacted}
(W)     add (1|M0)               r71.1<1>:d    r84.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r71.2<1>:d    r84.0<0;1,0>:d    17:w               {Compacted}
(W)     add (1|M0)               r71.3<1>:d    r84.0<0;1,0>:d    18:w               {Compacted}
(W)     add (1|M0)               r71.4<1>:d    r84.0<0;1,0>:d    19:w               {Compacted}
(W)     add (1|M0)               r71.5<1>:d    r84.0<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r71.6<1>:d    r84.0<0;1,0>:d    21:w               {Compacted}
(W)     add (1|M0)               r71.7<1>:d    r84.0<0;1,0>:d    22:w               {Compacted}
(W)     add (1|M0)               r83.0<1>:d    r84.0<0;1,0>:d    23:w               {Compacted}
(W)     add (1|M0)               r83.2<1>:d    r84.0<0;1,0>:d    25:w               {Compacted}
(W)     add (1|M0)               r83.3<1>:d    r84.0<0;1,0>:d    26:w               {Compacted}
(W)     add (1|M0)               r83.4<1>:d    r84.0<0;1,0>:d    27:w               {Compacted}
(W)     add (1|M0)               r83.5<1>:d    r84.0<0;1,0>:d    28:w               {Compacted}
(W)     add (1|M0)               r83.6<1>:d    r84.0<0;1,0>:d    29:w               {Compacted}
(W)     add (1|M0)               r83.7<1>:d    r84.0<0;1,0>:d    30:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r70.4<1>:ud   r84.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     add (1|M0)               r84.0<1>:d    r84.0<0;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     0:w                              
        shl (8|M0)               r81.0<1>:d    r4.0<1;1,0>:uw    2:w              
(W)     sel (1|M0)    (lt)f0.0   r70.5<1>:ud   r83.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r70.2<1>:ud   r70.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r70.0<1>:ud   r70.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r69.6<1>:ud   r69.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r69.4<1>:ud   r69.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r69.2<1>:ud   r69.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r69.0<1>:ud   r69.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r68.6<1>:ud   r68.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r68.4<1>:ud   r68.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r68.2<1>:ud   r68.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r68.0<1>:ud   r68.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.6<1>:ud   r43.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.4<1>:ud   r43.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.3<1>:ud   r70.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.2<1>:ud   r70.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.1<1>:ud   r71.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.0<1>:ud   r71.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.7<1>:ud   r71.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.6<1>:ud   r71.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.5<1>:ud   r71.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.4<1>:ud   r71.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.3<1>:ud   r71.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.2<1>:ud   r71.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.1<1>:ud   r83.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r42.0<1>:ud   r83.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.7<1>:ud    r83.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.6<1>:ud    r83.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r83.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r83.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.3<1>:ud    r83.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r84.0<0;1,0>:ud   r2.0<0;1,0>:ud  
L1296:
(W)     shl (1|M0)               r4.0<1>:d     r3.1<0;1,0>:d     5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r2.0<1>:d     r3.1<0;1,0>:d     6:w               {Compacted}
        mad (8|M0)               r5.0<1>:d     r4.0<0;0>:d       r82.0<1;0>:d      2304:w               {I@3}
        add (8|M0)               acc0.0<1>:d   r81.0<1;1,0>:d    r2.0<0;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22804500           {ExBSO,A@2,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        mad (8|M0)               r19.0<1>:d    acc0.0<1;0>:d     r70.2<0;0>:d      4608:w              
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r70.4<0;0>:d      4608:w              
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r70.0<0;0>:d      4608:w               {$5.src}
        send.ugm (8|M0)          r20      r19     null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r17      r14     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r19.0<1>:d    acc0.0<1;0>:d     r69.4<0;0>:d      4608:w               {$6.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r69.6<0;0>:d      4608:w               {$7.src}
        sync.nop                             null                             {Compacted,$4.src}
        send.ugm (8|M0)          r30      r5      null:0  a0.0        0x22201500           {ExBSO,A@3,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r69.2<0;0>:d      4608:w               {$8.src}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.1<0;1,0>:ud    0x47:uw             
        mov (8|M0)               r23.0<2>:hf   r20.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r19     null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r22.0<2>:hf   r17.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r15.0<2>:hf   r18.0<1;1,0>:f                  
        send.ugm (8|M0)          r17      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r19.0<1>:d    acc0.0<1;0>:d     r68.6<0;0>:d      4608:w               {$9.src}
        mov (8|M0)               r23.1<2>:uw   r4.0<2;1,0>:uw                  
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r69.0<0;0>:d      4608:w               {$10.src}
        mov (8|M0)               r22.1<2>:uw   r15.0<2;1,0>:uw                 
        mov (8|M0)               r24.0<2>:hf   r30.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r32.0<2>:hf   r31.0<1;1,0>:f                  
        send.ugm (8|M0)          r30      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r24.1<2>:uw   r32.0<2;1,0>:uw                 
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r68.4<0;0>:d      4608:w               {$11.src}
        mov (8|M0)               r26.0<2>:hf   r20.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                   {I@5}
        send.ugm (8|M0)          r20      r19     null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r25.0<2>:hf   r17.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r15.0<2>:hf   r18.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r17      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r26.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r25.1<2>:uw   r15.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r32.0<2>:hf   r31.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r27.0<2>:hf   r30.0<1;1,0>:f                  
        send.ugm (8|M0)          r30      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r27.1<2>:uw   r32.0<2;1,0>:uw                 
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r43.6<0;0>:d      4608:w               {$14.src}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r4.0<2>:hf    r21.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r29.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r29.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r15.0<2>:hf   r18.0<1;1,0>:f                   {I@4}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r68.0<0;0>:d      4608:w              
        mov (8|M0)               r28.0<2>:hf   r17.0<1;1,0>:f                  
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22201500           {ExBSO,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r28.1<2>:uw   r15.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r68.2<0;0>:d      4608:w              
        sync.nop                             null                             {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        dpas.8x8 (8|M0)          r44:f         r44:f             r6:hf             r22.0:hf         {$1}
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r23      r5      null:0  a0.0        0x22201500           {ExBSO,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r43.3<0;0>:d      4608:w               {$15.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r43.4<0;0>:d      4608:w               {$0.src}
        mov (8|M0)               r14.0<2>:hf   r31.0<1;1,0>:f                   {$14.dst}
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r43.2<0;0>:d      4608:w               {$5.src}
        mov (8|M0)               r34.0<2>:hf   r30.0<1;1,0>:f                  
        mov (8|M0)               r34.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mov (8|M0)               r36.0<2>:hf   r20.0<1;1,0>:f                   {$15.dst}
        mov (8|M0)               r22.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r43.0<0;0>:d      4608:w               {$6.src}
        mov (8|M0)               r35.0<2>:hf   r17.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r19.0<2>:hf   r18.0<1;1,0>:f                  
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r37.0<2>:hf   r23.0<1;1,0>:f                   {$5.dst}
        mov (8|M0)               r14.0<2>:hf   r24.0<1;1,0>:f                   {I@2}
        send.ugm (8|M0)          r23      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r36.1<2>:uw   r22.0<2;1,0>:uw                 
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r43.1<0;0>:d      4608:w               {$7.src}
        mov (8|M0)               r35.1<2>:uw   r19.0<2;1,0>:uw                 
        mov (8|M0)               r37.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r39.0<2>:hf   r20.0<1;1,0>:f                   {$6.dst}
        mov (8|M0)               r22.0<2>:hf   r21.0<1;1,0>:f                   {I@4}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r42.5<0;0>:d      4608:w               {$9.src}
        mov (8|M0)               r38.0<2>:hf   r17.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r19.0<2>:hf   r18.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r17      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        mov (8|M0)               r14.0<2>:hf   r24.0<1;1,0>:f                   {I@2}
        mov (8|M0)               r40.0<2>:hf   r23.0<1;1,0>:f                  
        mov (8|M0)               r40.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r42.7<0;0>:d      4608:w              
        mov (8|M0)               r39.1<2>:uw   r22.0<2;1,0>:uw                 
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r38.1<2>:uw   r19.0<2;1,0>:uw                 
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r42.4<0;0>:d      4608:w               {$11.src}
        mov (8|M0)               r26.0<2>:hf   r20.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r5.0<2>:hf    r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r42.2<0;0>:d      4608:w               {$12.src}
        mov (8|M0)               r41.0<2>:hf   r17.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r19.0<2>:hf   r18.0<1;1,0>:f                   {I@3}
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r42.6<0;0>:d      4608:w               {F@2}
        mov (8|M0)               r41.1<2>:uw   r19.0<2;1,0>:uw                  {F@1}
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r26.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r27.0<2>:hf   r22.0<1;1,0>:f                   {$11.dst}
        mov (8|M0)               r15.0<2>:hf   r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$14} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r42.3<0;0>:d      4608:w               {$13.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r42.1<0;0>:d      4608:w               {$14.src}
        mov (8|M0)               r27.1<2>:uw   r15.0<2;1,0>:uw                 
        dpas.8x8 (8|M0)          r52:f         r52:f             r6:hf             r34.0:hf         {$2}
        mov (8|M0)               r29.0<2>:hf   r20.0<1;1,0>:f                   {$12.dst}
        mov (8|M0)               r5.0<2>:hf    r21.0<1;1,0>:f                   {I@4}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22201500           {ExBSO,A@1,$15} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r29.1<2>:uw   r5.0<2;1,0>:uw                  
        mov (8|M0)               r28.0<2>:hf   r18.0<1;1,0>:f                   {$13.dst}
        mov (8|M0)               r24.0<2>:hf   r19.0<1;1,0>:f                  
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22201500           {ExBSO,A@1,$0} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r70.5<0;0>:d      4608:w               {$0.src}
        mov (8|M0)               r30.0<2>:hf   r22.0<1;1,0>:f                   {$14.dst}
        mov (8|M0)               r15.0<2>:hf   r23.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22201500           {ExBSO,A@1,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r28.1<2>:uw   r24.0<2;1,0>:uw                 
        mov (8|M0)               r30.1<2>:uw   r15.0<2;1,0>:uw                 
        sync.nop                             null                             {Compacted,$15.dst}
        mov (8|M0)               r5.0<2>:hf    r21.0<1;1,0>:f                   {I@4}
        mov (8|M0)               r32.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r32.1<2>:uw   r5.0<2;1,0>:uw                   {A@1}
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r42.0<0;0>:d      4608:w              
        send.ugm (8|M0)          r20      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r31.0<2>:hf   r18.0<1;1,0>:f                   {$0.dst}
        mov (8|M0)               r24.0<2>:hf   r19.0<1;1,0>:f                  
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22201500           {ExBSO,A@1,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r3.5<0;0>:d       4608:w               {$6.src}
        mov (8|M0)               r15.0<2>:hf   r23.0<1;1,0>:f                   {$5.dst}
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r3.6<0;0>:d       4608:w               {$7.src}
        mov (8|M0)               r33.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r33.1<2>:uw   r15.0<2;1,0>:uw                  {A@1}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r3.7<0;0>:d       4608:w              
        mov (8|M0)               r31.1<2>:uw   r24.0<2;1,0>:uw                 
        send.ugm (8|M0)          r22      r15     null:0  a0.0        0x22201500           {ExBSO,A@2,$8} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r3.4<0;0>:d       4608:w               {$8.src}
        sync.nop                             null                             {Compacted,I@2}
        dpas.8x8 (8|M0)          r60:f         r60:f             r6:hf             r26.0:hf         {$4}
        sync.nop                             null                             {Compacted,$6.dst}
        mov (8|M0)               r35.0<2>:hf   r20.0<1;1,0>:f                   {$2.src}
        mov (8|M0)               r14.0<2>:hf   r21.0<1;1,0>:f                  
        send.ugm (8|M0)          r20      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$9} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r34.0<2>:hf   r18.0<1;1,0>:f                   {$7.dst}
        mov (8|M0)               r4.0<2>:hf    r19.0<1;1,0>:f                  
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22201500           {ExBSO,A@1,$10} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r3.2<0;0>:d       4608:w               {$9.src}
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r3.3<0;0>:d       4608:w               {$10.src}
        mov (8|M0)               r35.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r34.1<2>:uw   r4.0<2;1,0>:uw                  
        mov (8|M0)               r36.0<2>:hf   r22.0<1;1,0>:f                   {$8.dst}
        mov (8|M0)               r24.0<2>:hf   r23.0<1;1,0>:f                  
        send.ugm (8|M0)          r22      r15     null:0  a0.0        0x22201500           {ExBSO,A@1,$11} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r36.1<2>:uw   r24.0<2;1,0>:uw                 
        mov (8|M0)               r38.0<2>:hf   r20.0<1;1,0>:f                   {$9.dst}
        mov (8|M0)               r14.0<2>:hf   r21.0<1;1,0>:f                   {I@3}
        send.ugm (8|M0)          r20      r5      null:0  a0.0        0x22201500           {ExBSO,A@1,$12} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r37.0<2>:hf   r18.0<1;1,0>:f                   {$10.dst}
        mov (8|M0)               r4.0<2>:hf    r19.0<1;1,0>:f                   {I@2}
        send.ugm (8|M0)          r18      r17     null:0  a0.0        0x22201500           {ExBSO,A@1,$13} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        mov (8|M0)               r38.1<2>:uw   r14.0<2;1,0>:uw                 
        mov (8|M0)               r37.1<2>:uw   r4.0<2;1,0>:uw                  
        sync.nop                             null                             {Compacted,$11.dst}
        mov (8|M0)               r24.0<2>:hf   r23.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r39.0<2>:hf   r22.0<1;1,0>:f                  
        mov (8|M0)               r39.1<2>:uw   r24.0<2;1,0>:uw                  {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        mov (8|M0)               r14.0<2>:hf   r21.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r41.0<2>:hf   r20.0<1;1,0>:f                  
        mov (8|M0)               r41.1<2>:uw   r14.0<2;1,0>:uw                  {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        mov (8|M0)               r4.0<2>:hf    r19.0<1;1,0>:f                   {I@3}
        mov (8|M0)               r40.0<2>:hf   r18.0<1;1,0>:f                  
        mov (8|M0)               r40.1<2>:uw   r4.0<2;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r72:f         r72:f             r6:hf             r34.0:hf         {$3}
(~f1.1) goto (8|M0)                          L4208                  L4208                
L4184:
(W)     add (1|M0)               r3.1<1>:d     r3.1<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L1296                                
L4208:
        join (8|M0)                          L15368                                
L4224:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r2.0<1>:d     r84.1<0;1,0>:d    0x9000:uw             
        shl (8|M0)               r85.0<1>:d    r82.0<1;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
        mov (8|M0)               r118.0<1>:f   r44.0<1;1,0>:f                   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$4.src}
        or (8|M0)                r27.0<1>:d    r2.0<0;1,0>:d     r82.0<1;1,0>:d   {Compacted,I@3}
(f0.0)  goto (8|M0)                          L4432                  L4432                
L4320:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,A@5,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L4432                  L4432                
L4384:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$15.dst}
L4432:
        join (8|M0)                          L15368                                
L4448:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r70.3<0;1,0>:ud   r2.2<0;1,0>:ud  
        shl (8|M0)               r4.0<1>:d     r27.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          null     r4      r118:1  a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L4800                  L4800                
L4520:
        mov (8|M0)               r117.0<1>:f   r45.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4608                  L4608                
L4544:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L4608                  L4656                
L4608:
        join (8|M0)                          L4656                                
L4624:
        mad (8|M0)               r26.0<1>:d    r82.0<1;0>:d      r70.3<0;0>:d      1152:w              
        goto (8|M0)                          L4656                  L4744                
L4656:
        join (8|M0)                          L4744                                
L4672:
        mad (8|M0)               r26.0<1>:d    r82.0<1;0>:d      r70.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.src}
        shl (8|M0)               r4.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
L4744:
        join (8|M0)                          L4800                                
L4760:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r117:1  a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4800:
        join (8|M0)                          L15368                                
L4816:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r70.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5144                  L5144                
L4848:
        mov (8|M0)               r116.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4936                  L4936                
L4872:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L4936                  L4984                
L4936:
        join (8|M0)                          L4984                                
L4952:
        mad (8|M0)               r25.0<1>:d    r82.0<1;0>:d      r70.1<0;0>:d      1152:w              
        goto (8|M0)                          L4984                  L5080                
L4984:
        join (8|M0)                          L5080                                
L5000:
        mad (8|M0)               r25.0<1>:d    r82.0<1;0>:d      r70.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6)                
        shl (8|M0)               r4.0<1>:d     r25.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r116.0<1>:f   r116.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$8.dst}
L5080:
        join (8|M0)                          L5144                                
L5096:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r4.0<1>:d     r25.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r116:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5144:
        join (8|M0)                          L15368                                
L5160:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r69.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5496                  L5496                
L5192:
        mov (8|M0)               r115.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5280                  L5280                
L5216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5280                  L5328                
L5280:
        join (8|M0)                          L5328                                
L5296:
        mad (8|M0)               r24.0<1>:d    r82.0<1;0>:d      r69.7<0;0>:d      1152:w              
        goto (8|M0)                          L5328                  L5424                
L5328:
        join (8|M0)                          L5424                                
L5344:
        mad (8|M0)               r24.0<1>:d    r82.0<1;0>:d      r69.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6,$9)                
        shl (8|M0)               r4.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
L5424:
        join (8|M0)                          L5496                                
L5440:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$9)                
        shl (8|M0)               r4.0<1>:d     r24.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r115:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5496:
        join (8|M0)                          L15368                                
L5512:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r69.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5848                  L5848                
L5544:
        mov (8|M0)               r114.0<1>:f   r48.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5632                  L5632                
L5568:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5632                  L5680                
L5632:
        join (8|M0)                          L5680                                
L5648:
        mad (8|M0)               r23.0<1>:d    r82.0<1;0>:d      r69.5<0;0>:d      1152:w              
        goto (8|M0)                          L5680                  L5776                
L5680:
        join (8|M0)                          L5776                                
L5696:
        mad (8|M0)               r23.0<1>:d    r82.0<1;0>:d      r69.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6,$9,$12)                
        shl (8|M0)               r4.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r114.0<1>:f   r114.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$14.dst}
L5776:
        join (8|M0)                          L5848                                
L5792:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$9,$12)                
        shl (8|M0)               r4.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r114:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5848:
        join (8|M0)                          L15368                                
L5864:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r69.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6200                  L6200                
L5896:
        mov (8|M0)               r113.0<1>:f   r49.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5984                  L5984                
L5920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5984                  L6032                
L5984:
        join (8|M0)                          L6032                                
L6000:
        mad (8|M0)               r22.0<1>:d    r82.0<1;0>:d      r69.3<0;0>:d      1152:w              
        goto (8|M0)                          L6032                  L6128                
L6032:
        join (8|M0)                          L6128                                
L6048:
        mad (8|M0)               r22.0<1>:d    r82.0<1;0>:d      r69.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6,$9,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
L6128:
        join (8|M0)                          L6200                                
L6144:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$9,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r113:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6200:
        join (8|M0)                          L15368                                
L6216:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r69.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6552                  L6552                
L6248:
        mov (8|M0)               r112.0<1>:f   r50.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L6336                  L6336                
L6272:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L6336                  L6384                
L6336:
        join (8|M0)                          L6384                                
L6352:
        mad (8|M0)               r21.0<1>:d    r82.0<1;0>:d      r69.1<0;0>:d      1152:w              
        goto (8|M0)                          L6384                  L6480                
L6384:
        join (8|M0)                          L6480                                
L6400:
        mad (8|M0)               r21.0<1>:d    r82.0<1;0>:d      r69.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6,$7,$9,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
L6480:
        join (8|M0)                          L6552                                
L6496:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$7,$9,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r112:1  a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6552:
        join (8|M0)                          L15368                                
L6568:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6904                  L6904                
L6600:
        mov (8|M0)               r111.0<1>:f   r51.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L6688                  L6688                
L6624:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L6688                  L6736                
L6688:
        join (8|M0)                          L6736                                
L6704:
        mad (8|M0)               r20.0<1>:d    r82.0<1;0>:d      r68.7<0;0>:d      1152:w              
        goto (8|M0)                          L6736                  L6832                
L6736:
        join (8|M0)                          L6832                                
L6752:
        mad (8|M0)               r20.0<1>:d    r82.0<1;0>:d      r68.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$6,$7,$9,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$14.dst}
L6832:
        join (8|M0)                          L6904                                
L6848:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($6,$7,$9,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r111:1  a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6904:
        join (8|M0)                          L15368                                
L6920:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r68.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7256                  L7256                
L6952:
        mov (8|M0)               r110.0<1>:f   r52.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L7040                  L7040                
L6976:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7040                  L7088                
L7040:
        join (8|M0)                          L7088                                
L7056:
        mad (8|M0)               r19.0<1>:d    r82.0<1;0>:d      r68.5<0;0>:d      1152:w              
        goto (8|M0)                          L7088                  L7184                
L7088:
        join (8|M0)                          L7184                                
L7104:
        mad (8|M0)               r19.0<1>:d    r82.0<1;0>:d      r68.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6,$7,$9,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$8.dst}
L7184:
        join (8|M0)                          L7256                                
L7200:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$7,$9,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r110:1  a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7256:
        join (8|M0)                          L15368                                
L7272:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r68.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7608                  L7608                
L7304:
        mov (8|M0)               r109.0<1>:f   r53.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L7392                  L7392                
L7328:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7392                  L7440                
L7392:
        join (8|M0)                          L7440                                
L7408:
        mad (8|M0)               r18.0<1>:d    r82.0<1;0>:d      r68.3<0;0>:d      1152:w              
        goto (8|M0)                          L7440                  L7536                
L7440:
        join (8|M0)                          L7536                                
L7456:
        mad (8|M0)               r18.0<1>:d    r82.0<1;0>:d      r68.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$6,$7,$9,$10,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$14.dst}
L7536:
        join (8|M0)                          L7608                                
L7552:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$7,$9,$10,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r109:1  a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7608:
        join (8|M0)                          L15368                                
L7624:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r68.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7960                  L7960                
L7656:
        mov (8|M0)               r108.0<1>:f   r54.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L7744                  L7744                
L7680:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7744                  L7792                
L7744:
        join (8|M0)                          L7792                                
L7760:
        mad (8|M0)               r17.0<1>:d    r82.0<1;0>:d      r68.1<0;0>:d      1152:w              
        goto (8|M0)                          L7792                  L7888                
L7792:
        join (8|M0)                          L7888                                
L7808:
        mad (8|M0)               r17.0<1>:d    r82.0<1;0>:d      r68.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$9,$10,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
L7888:
        join (8|M0)                          L7960                                
L7904:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$5,$6,$7,$9,$10,$11,$12,$15)                
        shl (8|M0)               r4.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r108:1  a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7960:
        join (8|M0)                          L15368                                
L7976:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r43.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8312                  L8312                
L8008:
        mov (8|M0)               r107.0<1>:f   r55.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L8096                  L8096                
L8032:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8096                  L8144                
L8096:
        join (8|M0)                          L8144                                
L8112:
        mad (8|M0)               r16.0<1>:d    r82.0<1;0>:d      r43.7<0;0>:d      1152:w              
        goto (8|M0)                          L8144                  L8240                
L8144:
        join (8|M0)                          L8240                                
L8160:
        mad (8|M0)               r16.0<1>:d    r82.0<1;0>:d      r43.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$9,$10,$11,$12,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
L8240:
        join (8|M0)                          L8312                                
L8256:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$5,$6,$7,$9,$10,$11,$12,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r107:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8312:
        join (8|M0)                          L15368                                
L8328:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r43.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8664                  L8664                
L8360:
        mov (8|M0)               r106.0<1>:f   r56.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L8448                  L8448                
L8384:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8448                  L8496                
L8448:
        join (8|M0)                          L8496                                
L8464:
        mad (8|M0)               r15.0<1>:d    r82.0<1;0>:d      r43.5<0;0>:d      1152:w              
        goto (8|M0)                          L8496                  L8592                
L8496:
        join (8|M0)                          L8592                                
L8512:
        mad (8|M0)               r15.0<1>:d    r82.0<1;0>:d      r43.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
L8592:
        join (8|M0)                          L8664                                
L8608:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$5,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r106:1  a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8664:
        join (8|M0)                          L15368                                
L8680:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r70.6<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9016                  L9016                
L8712:
        mov (8|M0)               r105.0<1>:f   r57.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L8800                  L8800                
L8736:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8800                  L8848                
L8800:
        join (8|M0)                          L8848                                
L8816:
        mad (8|M0)               r14.0<1>:d    r82.0<1;0>:d      r70.6<0;0>:d      1152:w              
        goto (8|M0)                          L8848                  L8944                
L8848:
        join (8|M0)                          L8944                                
L8864:
        mad (8|M0)               r14.0<1>:d    r82.0<1;0>:d      r70.6<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$4.dst}
L8944:
        join (8|M0)                          L9016                                
L8960:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r105:1  a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9016:
        join (8|M0)                          L15368                                
L9032:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r70.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9368                  L9368                
L9064:
        mov (8|M0)               r104.0<1>:f   r58.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L9152                  L9152                
L9088:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L9152                  L9200                
L9152:
        join (8|M0)                          L9200                                
L9168:
        mad (8|M0)               r13.0<1>:d    r82.0<1;0>:d      r70.7<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L9200                  L9296                
L9200:
        join (8|M0)                          L9296                                
L9216:
        mad (8|M0)               r13.0<1>:d    r82.0<1;0>:d      r70.7<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
L9296:
        join (8|M0)                          L9368                                
L9312:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r104:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9368:
        join (8|M0)                          L15368                                
L9384:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9720                  L9720                
L9416:
        mov (8|M0)               r103.0<1>:f   r59.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L9504                  L9504                
L9440:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L9504                  L9552                
L9504:
        join (8|M0)                          L9552                                
L9520:
        mad (8|M0)               r12.0<1>:d    r82.0<1;0>:d      r71.0<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L9552                  L9648                
L9552:
        join (8|M0)                          L9648                                
L9568:
        mad (8|M0)               r12.0<1>:d    r82.0<1;0>:d      r71.0<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$15.dst}
L9648:
        join (8|M0)                          L9720                                
L9664:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r103:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9720:
        join (8|M0)                          L15368                                
L9736:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L10088                  L10088                
L9768:
        mov (8|M0)               r102.0<1>:f   r60.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L9856                  L9856                
L9792:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L9856                  L9912                
L9856:
        join (8|M0)                          L9912                                
L9872:
(W)     mul (1|M0)               r2.0<1>:d     r71.1<0;1,0>:d    1152:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        or (8|M0)                r11.0<1>:d    r2.0<0;1,0>:d     r82.0<1;1,0>:d   {Compacted,I@1}
        goto (8|M0)                          L9912                  L10016                
L9912:
        join (8|M0)                          L10016                                
L9928:
(W)     mul (1|M0)               r2.0<1>:d     r71.1<0;1,0>:d    1152:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
        or (8|M0)                r11.0<1>:d    r2.0<0;1,0>:d     r82.0<1;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$1.dst}
L10016:
        join (8|M0)                          L10088                                
L10032:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r102:1  a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10088:
        join (8|M0)                          L15368                                
L10104:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.2<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L10440                  L10440                
L10136:
        mov (8|M0)               r101.0<1>:f   r61.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L10224                  L10224                
L10160:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10224                  L10272                
L10224:
        join (8|M0)                          L10272                                
L10240:
        mad (8|M0)               r10.0<1>:d    r82.0<1;0>:d      r71.2<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L10272                  L10368                
L10272:
        join (8|M0)                          L10368                                
L10288:
        mad (8|M0)               r10.0<1>:d    r82.0<1;0>:d      r71.2<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$14.dst}
L10368:
        join (8|M0)                          L10440                                
L10384:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r101:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10440:
        join (8|M0)                          L15368                                
L10456:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L10792                  L10792                
L10488:
        mov (8|M0)               r100.0<1>:f   r62.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L10576                  L10576                
L10512:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10576                  L10624                
L10576:
        join (8|M0)                          L10624                                
L10592:
        mad (8|M0)               r9.0<1>:d     r82.0<1;0>:d      r71.3<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L10624                  L10720                
L10624:
        join (8|M0)                          L10720                                
L10640:
        mad (8|M0)               r9.0<1>:d     r82.0<1;0>:d      r71.3<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$2.dst}
L10720:
        join (8|M0)                          L10792                                
L10736:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r100:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10792:
        join (8|M0)                          L15368                                
L10808:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.4<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11144                  L11144                
L10840:
        mov (8|M0)               r98.0<1>:f    r63.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L10928                  L10928                
L10864:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10928                  L10976                
L10928:
        join (8|M0)                          L10976                                
L10944:
        mad (8|M0)               r8.0<1>:d     r82.0<1;0>:d      r71.4<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L10976                  L11072                
L10976:
        join (8|M0)                          L11072                                
L10992:
        mad (8|M0)               r8.0<1>:d     r82.0<1;0>:d      r71.4<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$0.dst}
L11072:
        join (8|M0)                          L11144                                
L11088:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r98:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11144:
        join (8|M0)                          L15368                                
L11160:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L11496                  L11496                
L11192:
        mov (8|M0)               r97.0<1>:f    r64.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L11280                  L11280                
L11216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11280                  L11328                
L11280:
        join (8|M0)                          L11328                                
L11296:
        mad (8|M0)               r7.0<1>:d     r82.0<1;0>:d      r71.5<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L11328                  L11424                
L11328:
        join (8|M0)                          L11424                                
L11344:
        mad (8|M0)               r7.0<1>:d     r82.0<1;0>:d      r71.5<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$12.dst}
L11424:
        join (8|M0)                          L11496                                
L11440:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r97:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11496:
        join (8|M0)                          L15368                                
L11512:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r71.6<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11848                  L11848                
L11544:
        mov (8|M0)               r96.0<1>:f    r65.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L11632                  L11632                
L11568:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11632                  L11680                
L11632:
        join (8|M0)                          L11680                                
L11648:
        mad (8|M0)               r6.0<1>:d     r82.0<1;0>:d      r71.6<0;0>:d      1152:w               {$3.src}
        goto (8|M0)                          L11680                  L11776                
L11680:
        join (8|M0)                          L11776                                
L11696:
        mad (8|M0)               r6.0<1>:d     r82.0<1;0>:d      r71.6<0;0>:d      1152:w               {$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$11.dst}
L11776:
        join (8|M0)                          L11848                                
L11792:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r96:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11848:
        join (8|M0)                          L15368                                
L11864:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r71.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L12200                  L12200                
L11896:
        mov (8|M0)               r95.0<1>:f    r66.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L11984                  L11984                
L11920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11984                  L12032                
L11984:
        join (8|M0)                          L12032                                
L12000:
        mad (8|M0)               r127.0<1>:d   r82.0<1;0>:d      r71.7<0;0>:d      1152:w              
        goto (8|M0)                          L12032                  L12128                
L12032:
        join (8|M0)                          L12128                                
L12048:
        mad (8|M0)               r127.0<1>:d   r82.0<1;0>:d      r71.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r127.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$5.dst}
L12128:
        join (8|M0)                          L12200                                
L12144:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r127.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r95:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12200:
        join (8|M0)                          L15368                                
L12216:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L12552                  L12552                
L12248:
        mov (8|M0)               r94.0<1>:f    r67.0<1;1,0>:f                   {Compacted,$4.dst}
(f0.0)  goto (8|M0)                          L12336                  L12336                
L12272:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L12336                  L12384                
L12336:
        join (8|M0)                          L12384                                
L12352:
        mad (8|M0)               r126.0<1>:d   r82.0<1;0>:d      r83.0<0;0>:d      1152:w              
        goto (8|M0)                          L12384                  L12480                
L12384:
        join (8|M0)                          L12480                                
L12400:
        mad (8|M0)               r126.0<1>:d   r82.0<1;0>:d      r83.0<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$13.dst}
L12480:
        join (8|M0)                          L12552                                
L12496:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r94:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12552:
        join (8|M0)                          L15368                                
L12568:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L12904                  L12904                
L12600:
        mov (8|M0)               r93.0<1>:f    r72.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L12688                  L12688                
L12624:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L12688                  L12736                
L12688:
        join (8|M0)                          L12736                                
L12704:
        mad (8|M0)               r125.0<1>:d   r82.0<1;0>:d      r83.1<0;0>:d      1152:w              
        goto (8|M0)                          L12736                  L12832                
L12736:
        join (8|M0)                          L12832                                
L12752:
        mad (8|M0)               r125.0<1>:d   r82.0<1;0>:d      r83.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r125.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$3.dst}
L12832:
        join (8|M0)                          L12904                                
L12848:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r125.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r93:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12904:
        join (8|M0)                          L15368                                
L12920:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.2<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L13256                  L13256                
L12952:
        mov (8|M0)               r92.0<1>:f    r73.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L13040                  L13040                
L12976:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13040                  L13088                
L13040:
        join (8|M0)                          L13088                                
L13056:
        mad (8|M0)               r124.0<1>:d   r82.0<1;0>:d      r83.2<0;0>:d      1152:w              
        goto (8|M0)                          L13088                  L13184                
L13088:
        join (8|M0)                          L13184                                
L13104:
        mad (8|M0)               r124.0<1>:d   r82.0<1;0>:d      r83.2<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r124.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$9.dst}
L13184:
        join (8|M0)                          L13256                                
L13200:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r124.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r92:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13256:
        join (8|M0)                          L15368                                
L13272:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L13608                  L13608                
L13304:
        mov (8|M0)               r91.0<1>:f    r74.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L13392                  L13392                
L13328:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13392                  L13440                
L13392:
        join (8|M0)                          L13440                                
L13408:
        mad (8|M0)               r123.0<1>:d   r82.0<1;0>:d      r83.3<0;0>:d      1152:w              
        goto (8|M0)                          L13440                  L13536                
L13440:
        join (8|M0)                          L13536                                
L13456:
        mad (8|M0)               r123.0<1>:d   r82.0<1;0>:d      r83.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$7.dst}
L13536:
        join (8|M0)                          L13608                                
L13552:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r91:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13608:
        join (8|M0)                          L15368                                
L13624:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.4<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L13960                  L13960                
L13656:
        mov (8|M0)               r90.0<1>:f    r75.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L13744                  L13744                
L13680:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13744                  L13792                
L13744:
        join (8|M0)                          L13792                                
L13760:
        mad (8|M0)               r122.0<1>:d   r82.0<1;0>:d      r83.4<0;0>:d      1152:w              
        goto (8|M0)                          L13792                  L13888                
L13792:
        join (8|M0)                          L13888                                
L13808:
        mad (8|M0)               r122.0<1>:d   r82.0<1;0>:d      r83.4<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$10.dst}
L13888:
        join (8|M0)                          L13960                                
L13904:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r90:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13960:
        join (8|M0)                          L15368                                
L13976:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L14312                  L14312                
L14008:
        mov (8|M0)               r89.0<1>:f    r76.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L14096                  L14096                
L14032:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L14096                  L14144                
L14096:
        join (8|M0)                          L14144                                
L14112:
        mad (8|M0)               r121.0<1>:d   r82.0<1;0>:d      r83.5<0;0>:d      1152:w              
        goto (8|M0)                          L14144                  L14240                
L14144:
        join (8|M0)                          L14240                                
L14160:
        mad (8|M0)               r121.0<1>:d   r82.0<1;0>:d      r83.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$8.dst}
L14240:
        join (8|M0)                          L14312                                
L14256:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r89:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14312:
        join (8|M0)                          L15368                                
L14328:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.6<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L14664                  L14664                
L14360:
        mov (8|M0)               r88.0<1>:f    r77.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L14448                  L14448                
L14384:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L14448                  L14496                
L14448:
        join (8|M0)                          L14496                                
L14464:
        mad (8|M0)               r120.0<1>:d   r82.0<1;0>:d      r83.6<0;0>:d      1152:w              
        goto (8|M0)                          L14496                  L14592                
L14496:
        join (8|M0)                          L14592                                
L14512:
        mad (8|M0)               r120.0<1>:d   r82.0<1;0>:d      r83.6<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$4.dst}
L14592:
        join (8|M0)                          L14664                                
L14608:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r88:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14664:
        join (8|M0)                          L15368                                
L14680:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r83.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L15016                  L15016                
L14712:
        mov (8|M0)               r87.0<1>:f    r78.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L14800                  L14800                
L14736:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L14800                  L14848                
L14800:
        join (8|M0)                          L14848                                
L14816:
        mad (8|M0)               r119.0<1>:d   r82.0<1;0>:d      r83.7<0;0>:d      1152:w              
        goto (8|M0)                          L14848                  L14944                
L14848:
        join (8|M0)                          L14944                                
L14864:
        mad (8|M0)               r119.0<1>:d   r82.0<1;0>:d      r83.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$6.dst}
L14944:
        join (8|M0)                          L15016                                
L14960:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r87:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15016:
        join (8|M0)                          L15368                                
L15032:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r84.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L15368                  L15368                
L15064:
        mov (8|M0)               r86.0<1>:f    r79.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L15152                  L15152                
L15088:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r85     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L15152                  L15200                
L15152:
        join (8|M0)                          L15200                                
L15168:
        mad (8|M0)               r99.0<1>:d    r82.0<1;0>:d      r84.0<0;0>:d      1152:w              
        goto (8|M0)                          L15200                  L15296                
L15200:
        join (8|M0)                          L15296                                
L15216:
        mad (8|M0)               r99.0<1>:d    r82.0<1;0>:d      r84.0<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r99.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$15.dst}
L15296:
        join (8|M0)                          L15368                                
L15312:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r99.0<1;1,0>:d    2:w               {Compacted,$0.src}
        send.ugm (8|M0)          null     r4      r86:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15368:
        join (8|M0)                          L15384                                
L15384:
(W)     mov (8|M0)               r127.0<1>:f   r80.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15408:
(W)     mov (8|M0)              null<1>:ud    0xD37E242:ud                             
(W)     mov (8|M0)              null<1>:ud    0x85B39176:ud                             
(W)     mov (8|M0)              null<1>:ud    0x0:ud                             
(W)     mov (8|M0)              null<1>:ud    0x1:ud                             
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
        illegal                
