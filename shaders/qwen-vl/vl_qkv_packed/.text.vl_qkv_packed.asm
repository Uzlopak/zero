L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r17.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r34.0<1>:d    r17.6<0;1,0>:d                   {A@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r34.1<1>:d    r34.0<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r17.1<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r17.8<0;1,0>:ub   3:w              
        mov (8|M0)               r40.0<1>:d    r3.0<1;1,0>:w                    {I@4}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r34.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@4}
        add3 (8|M0)              r42.0<1>:d    r2.5<0;0>:d       r4.0<0;0>:d       r40.0<1>:d       {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r42.0<1;1,0>:ud   0xD80:uw              {I@1}
(~f0.0) goto (8|M0)                          L8888                  L8888                
L248:
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r36.0<1>:d    r34.1<0;1,0>:d    24:w               {Compacted}
(W)     add (1|M0)               r36.1<1>:d    r34.1<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r36.2<1>:d    r34.1<0;1,0>:d    2:w              
(W)     add (1|M0)               r36.3<1>:d    r34.1<0;1,0>:d    3:w              
(W)     add (1|M0)               r36.4<1>:d    r34.1<0;1,0>:d    4:w              
(W)     add (1|M0)               r36.5<1>:d    r34.1<0;1,0>:d    5:w              
(W)     add (1|M0)               r36.6<1>:d    r34.1<0;1,0>:d    6:w              
(W)     add (1|M0)               r36.7<1>:d    r34.1<0;1,0>:d    7:w              
(W)     add (1|M0)               r37.0<1>:d    r34.1<0;1,0>:d    8:w               {Compacted}
(W)     add (1|M0)               r37.1<1>:d    r34.1<0;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r37.2<1>:d    r34.1<0;1,0>:d    10:w              
(W)     add (1|M0)               r37.3<1>:d    r34.1<0;1,0>:d    11:w              
(W)     add (1|M0)               r37.4<1>:d    r34.1<0;1,0>:d    12:w              
(W)     add (1|M0)               r37.5<1>:d    r34.1<0;1,0>:d    13:w              
(W)     add (1|M0)               r37.6<1>:d    r34.1<0;1,0>:d    14:w              
(W)     add (1|M0)               r37.7<1>:d    r34.1<0;1,0>:d    15:w              
(W)     add (1|M0)               r41.0<1>:d    r34.1<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r41.1<1>:d    r34.1<0;1,0>:d    17:w               {Compacted}
(W)     add (1|M0)               r41.2<1>:d    r34.1<0;1,0>:d    18:w              
(W)     add (1|M0)               r41.3<1>:d    r34.1<0;1,0>:d    19:w              
(W)     add (1|M0)               r41.4<1>:d    r34.1<0;1,0>:d    20:w              
(W)     add (1|M0)               r41.5<1>:d    r34.1<0;1,0>:d    21:w              
(W)     add (1|M0)               r41.6<1>:d    r34.1<0;1,0>:d    22:w              
(W)     add (1|M0)               r41.7<1>:d    r34.1<0;1,0>:d    23:w              
(W)     add (1|M0)               r44.0<1>:d    r34.1<0;1,0>:d    25:w               {Compacted}
(W)     add (1|M0)               r44.1<1>:d    r34.1<0;1,0>:d    26:w               {Compacted}
(W)     add (1|M0)               r44.2<1>:d    r34.1<0;1,0>:d    27:w              
(W)     add (1|M0)               r44.3<1>:d    r34.1<0;1,0>:d    28:w              
(W)     add (1|M0)               r44.4<1>:d    r34.1<0;1,0>:d    29:w              
(W)     add (1|M0)               r44.5<1>:d    r34.1<0;1,0>:d    30:w              
(W)     add (1|M0)               r44.6<1>:d    r34.1<0;1,0>:d    31:w              
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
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
(W)     mov (1|M0)               r43.2<1>:d    0:w                              
(W)     sel (1|M0)    (lt)f0.0   r34.3<1>:ud   r34.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.2<1>:ud   r36.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.4<1>:ud   r36.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.5<1>:ud   r36.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.6<1>:ud   r36.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.7<1>:ud   r36.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.0<1>:ud   r36.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.1<1>:ud   r36.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.2<1>:ud   r36.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.3<1>:ud   r37.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.4<1>:ud   r37.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.5<1>:ud   r37.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.6<1>:ud   r37.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.7<1>:ud   r37.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.0<1>:ud   r37.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.1<1>:ud   r37.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.2<1>:ud   r37.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.3<1>:ud   r41.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.4<1>:ud   r41.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.5<1>:ud   r41.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.6<1>:ud   r41.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.7<1>:ud   r41.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.0<1>:ud   r41.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.1<1>:ud   r41.6<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.2<1>:ud   r41.7<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.3<1>:ud   r44.0<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.4<1>:ud   r44.1<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.5<1>:ud   r44.2<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.6<1>:ud   r44.3<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.7<1>:ud   r44.4<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.0<1>:ud   r44.5<0;1,0>:ud   r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.1<1>:ud   r44.6<0;1,0>:ud   r2.5<0;1,0>:ud  
L1472:
(W)     shl (1|M0)               r2.5<1>:d     r43.2<0;1,0>:d    3:w              
(W)     shl (1|M0)               r4.0<1>:d     r43.2<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r40.0<1;1,0>:d   {I@3}
        mad (8|M0)               r3.0<1>:d     r4.0<0;0>:d       r42.0<1;0>:d      2304:w               {I@3}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r34.3<0;0>:d      576:w              
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r5       r3      null:0  a0.0        0x22804500           {ExBSO,A@2,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r34.4<0;0>:d      576:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r34.5<0;0>:d      576:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r34.6<0;0>:d      576:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r34.7<0;0>:d      576:w               {$4.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r35.0<0;0>:d      576:w               {$5.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r35.1<0;0>:d      576:w               {$6.src}
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r35.2<0;0>:d      576:w               {$7.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r21      r4      null:0  a0.0        0x22100500           {ExBSO,A@5,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r3      null:0  a0.0        0x22100500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r35.3<0;0>:d      576:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r35.4<0;0>:d      576:w               {$9.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r35.5<0;0>:d      576:w               {$10.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        send.ugm (8|M0)          r26      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r35.6<0;0>:d      576:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r35.7<0;0>:d      576:w               {$12.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r38.0<0;0>:d      576:w               {$13.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r38.1<0;0>:d      576:w               {$14.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r38.2<0;0>:d      576:w               {$15.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$11.src}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r29      r15     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r16     null:0  a0.0        0x22100500           {ExBSO,A@4,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r38.3<0;0>:d      576:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r38.4<0;0>:d      576:w               {$2.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$0.src}
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r38.5<0;0>:d      576:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r38.6<0;0>:d      576:w               {$5.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r38.7<0;0>:d      576:w               {$6.src}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r43.2<0;1,0>:ud   0x47:uw             
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$11,$12)                
        dpas.8x8 (8|M0)          r72:f         r72:f             r5:hf             r18.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r18      r15     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.0<0;0>:d      576:w              
        send.ugm (8|M0)          r19      r16     null:0  a0.0        0x22100500           {ExBSO,A@6,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$7.src}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22100500           {ExBSO,A@6,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r21      r3      null:0  a0.0        0x22100500           {ExBSO,A@5,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22100500           {ExBSO,A@4,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.1<0;0>:d      576:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r39.2<0;0>:d      576:w               {$9.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r34.2<0;0>:d      576:w               {$10.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r39.3<0;0>:d      576:w               {$11.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r39.4<0;0>:d      576:w               {$12.src}
        shl (8|M0)               r16.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r24      r16     null:0  a0.0        0x22100500           {ExBSO,A@5,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.5<0;0>:d      576:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r39.6<0;0>:d      576:w               {$14.src}
        shl (8|M0)               r16.0<1>:d    acc2.0<1;1,0>:d   2:w               {$13.src}
        sync.allwr                           ($0,$2,$13,$14,$15)                
        dpas.8x8 (8|M0)          r64:f         r64:f             r5:hf             r26.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r26      r3      null:0  a0.0        0x22100500           {ExBSO,A@6,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r14     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r15     null:0  a0.0        0x22100500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.7<0;0>:d      576:w              
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.0<0;0>:d      576:w               {$0.src}
        mad (8|M0)               acc0.0<1>:d   acc0.0<1;0>:d     r43.1<0;0>:d      576:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$15.src}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$4.src}
        send.ugm (8|M0)          r29      r16     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$15)                
        dpas.8x8 (8|M0)          r56:f         r56:f             r5:hf             r18.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r48:f         r48:f             r5:hf             r26.0:hf         {$2}
(~f1.1) goto (8|M0)                          L3152                  L3152                
L3120:
(W)     add (1|M0)               r43.2<1>:d    r43.2<0;1,0>:d    1:w              
(W)     jmpi                                 L1472                                
L3152:
        join (8|M0)                          L8888                                
L3168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r45.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r34.0<0;1,0>:d    0xB000:uw             
(W)     mach (1|M0)              r5.0<1>:d     r34.0<0;1,0>:d    110592:d               {$2.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.1<0;1,0>:ud   r2.0<0;1,0>:ud  
        or (8|M0)                acc0.0<1>:d   r5.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3464                  L3464                
L3352:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.1<0;0>:d      3456:w              
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3464:
        join (8|M0)                          L8888                                
L3480:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L3624                  L3624                
L3512:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.2<0;0>:d      3456:w              
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     r74.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3624:
        join (8|M0)                          L8888                                
L3640:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L3792                  L3792                
L3672:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.3<0;0>:d      3456:w              
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r4.0<1>:f     r75.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3792:
        join (8|M0)                          L8888                                
L3808:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L3968                  L3968                
L3840:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3968:
        join (8|M0)                          L8888                                
L3984:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4144                  L4144                
L4016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     r77.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4144:
        join (8|M0)                          L8888                                
L4160:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4320                  L4320                
L4192:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$6,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4320:
        join (8|M0)                          L8888                                
L4336:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4496                  L4496                
L4368:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.7<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$6,$8,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r79.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.src}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4496:
        join (8|M0)                          L8888                                
L4512:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4680                  L4680                
L4544:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$6,$8,$11,$14)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4680:
        join (8|M0)                          L8888                                
L4696:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4864                  L4864                
L4728:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$6,$8,$11,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r65.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4864:
        join (8|M0)                          L8888                                
L4880:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5048                  L5048                
L4912:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$5,$6,$8,$11,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r66.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5048:
        join (8|M0)                          L8888                                
L5064:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5232                  L5232                
L5096:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.3<0;0>:d      3456:w              
        sync.allrd                           ($0,$4,$5,$6,$8,$9,$11,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r67.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5232:
        join (8|M0)                          L8888                                
L5248:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5416                  L5416                
L5280:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$3,$4,$5,$6,$8,$9,$11,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r68.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5416:
        join (8|M0)                          L8888                                
L5432:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5600                  L5600                
L5464:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$3,$4,$5,$6,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r69.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5600:
        join (8|M0)                          L8888                                
L5616:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5776                  L5776                
L5648:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r70.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5776:
        join (8|M0)                          L8888                                
L5792:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5952                  L5952                
L5824:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r37.7<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r71.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5952:
        join (8|M0)                          L8888                                
L5968:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6136                  L6136                
L6000:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r56.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6136:
        join (8|M0)                          L8888                                
L6152:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6320                  L6320                
L6184:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6320:
        join (8|M0)                          L8888                                
L6336:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6504                  L6504                
L6368:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r58.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6504:
        join (8|M0)                          L8888                                
L6520:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6688                  L6688                
L6552:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.3<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r59.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6688:
        join (8|M0)                          L8888                                
L6704:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6872                  L6872                
L6736:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r60.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6872:
        join (8|M0)                          L8888                                
L6888:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7056                  L7056                
L6920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r61.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7056:
        join (8|M0)                          L8888                                
L7072:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7240                  L7240                
L7104:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r62.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7240:
        join (8|M0)                          L8888                                
L7256:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7416                  L7416                
L7288:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r41.7<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r63.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7416:
        join (8|M0)                          L8888                                
L7432:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7600                  L7600                
L7464:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r36.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r48.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7600:
        join (8|M0)                          L8888                                
L7616:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7784                  L7784                
L7648:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.0<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r49.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7784:
        join (8|M0)                          L8888                                
L7800:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r44.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7968                  L7968                
L7832:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.1<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r50.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7968:
        join (8|M0)                          L8888                                
L7984:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8152                  L8152                
L8016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.2<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r51.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8152:
        join (8|M0)                          L8888                                
L8168:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r44.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8336                  L8336                
L8200:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.3<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r52.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8336:
        join (8|M0)                          L8888                                
L8352:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r44.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8520                  L8520                
L8384:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.4<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r53.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8520:
        join (8|M0)                          L8888                                
L8536:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r44.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8704                  L8704                
L8568:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.5<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r54.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8704:
        join (8|M0)                          L8888                                
L8720:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r44.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8888                  L8888                
L8752:
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r42.0<1;0>:d      r44.6<0;0>:d      3456:w              
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r3       r45     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r4.0<1>:f     r55.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r5      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8888:
        join (8|M0)                          L8904                                
L8904:
(W)     mov (8|M0)               r127.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8928:
(W)     mov (16|M0)              null<1>:ud    0xCBB8692E:ud                             
(W)     mov (16|M0)              null<1>:ud    0x103A4A79:ud                             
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
