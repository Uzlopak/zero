L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r72.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r74.1<1>:d    r72.6<0;1,0>:d                   {A@1}
        mov (8|M0)               r5.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r74.0<1>:d    r74.1<0;1,0>:d    5:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.0<1>:d     r72.1<0;1,0>:d    7:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r72.8<0;1,0>:ub   3:w              
        mov (8|M0)               r79.0<1>:d    r5.0<1;1,0>:w                    {I@4}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r74.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@4}
        add3 (8|M0)              r78.0<1>:d    r2.0<0;0>:d       r4.0<0;0>:d       r79.0<1>:d       {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r78.0<1;1,0>:ud   0x480:uw              {I@1}
(~f0.0) goto (8|M0)                          L14088                  L14088                
L240:
(W)     add (1|M0)               r2.0<1>:d     r2.2<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r73.1<1>:d    r74.0<0;1,0>:d    24:w               {Compacted}
(W)     add (1|M0)               r39.3<1>:d    r74.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r39.1<1>:d    r74.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r38.7<1>:d    r74.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r38.5<1>:d    r74.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r38.3<1>:d    r74.0<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r38.1<1>:d    r74.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r37.7<1>:d    r74.0<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r37.5<1>:d    r74.0<0;1,0>:d    8:w               {Compacted}
(W)     add (1|M0)               r37.3<1>:d    r74.0<0;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r37.1<1>:d    r74.0<0;1,0>:d    10:w               {Compacted}
(W)     add (1|M0)               r36.7<1>:d    r74.0<0;1,0>:d    11:w               {Compacted}
(W)     add (1|M0)               r36.5<1>:d    r74.0<0;1,0>:d    12:w               {Compacted}
(W)     add (1|M0)               r36.3<1>:d    r74.0<0;1,0>:d    13:w               {Compacted}
(W)     add (1|M0)               r36.1<1>:d    r74.0<0;1,0>:d    14:w               {Compacted}
(W)     add (1|M0)               r35.7<1>:d    r74.0<0;1,0>:d    15:w               {Compacted}
(W)     add (1|M0)               r35.5<1>:d    r74.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r35.3<1>:d    r74.0<0;1,0>:d    17:w               {Compacted}
(W)     add (1|M0)               r35.1<1>:d    r74.0<0;1,0>:d    18:w               {Compacted}
(W)     add (1|M0)               r34.7<1>:d    r74.0<0;1,0>:d    19:w               {Compacted}
(W)     add (1|M0)               r34.5<1>:d    r74.0<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r39.6<1>:d    r74.0<0;1,0>:d    21:w               {Compacted}
(W)     add (1|M0)               r39.7<1>:d    r74.0<0;1,0>:d    22:w               {Compacted}
(W)     add (1|M0)               r73.0<1>:d    r74.0<0;1,0>:d    23:w               {Compacted}
(W)     add (1|M0)               r73.2<1>:d    r74.0<0;1,0>:d    25:w               {Compacted}
(W)     add (1|M0)               r73.3<1>:d    r74.0<0;1,0>:d    26:w               {Compacted}
(W)     add (1|M0)               r73.4<1>:d    r74.0<0;1,0>:d    27:w               {Compacted}
(W)     add (1|M0)               r73.5<1>:d    r74.0<0;1,0>:d    28:w               {Compacted}
(W)     add (1|M0)               r73.6<1>:d    r74.0<0;1,0>:d    29:w               {Compacted}
(W)     add (1|M0)               r73.7<1>:d    r74.0<0;1,0>:d    30:w               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r39.4<1>:ud   r74.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     add (1|M0)               r74.0<1>:d    r74.0<0;1,0>:d    31:w               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.1<1>:d     0:w                              
(W)     sel (1|M0)    (lt)f0.0   r39.5<1>:ud   r73.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.2<1>:ud   r39.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.0<1>:ud   r39.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.6<1>:ud   r38.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.4<1>:ud   r38.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.2<1>:ud   r38.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.0<1>:ud   r38.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r37.6<1>:ud   r37.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r37.4<1>:ud   r37.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r37.2<1>:ud   r37.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r37.0<1>:ud   r37.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r36.6<1>:ud   r36.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r36.4<1>:ud   r36.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r36.2<1>:ud   r36.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r36.0<1>:ud   r36.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.6<1>:ud   r35.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.4<1>:ud   r35.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.2<1>:ud   r35.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.0<1>:ud   r35.1<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.6<1>:ud   r34.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.4<1>:ud   r34.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.3<1>:ud   r39.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.2<1>:ud   r39.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.1<1>:ud   r73.0<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r34.0<1>:ud   r73.2<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.7<1>:ud    r73.3<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.6<1>:ud    r73.4<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r73.5<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r73.6<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.3<1>:ud    r73.7<0;1,0>:ud   r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.2<1>:ud    r74.0<0;1,0>:ud   r2.0<0;1,0>:ud  
L1280:
(W)     shl (1|M0)               r2.0<1>:d     r3.1<0;1,0>:d     3:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r3.1<0;1,0>:d     5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r79.0<1;1,0>:d   {I@3}
        mad (8|M0)               r5.0<1>:d     r4.0<0;0>:d       r78.0<1;0>:d      2304:w               {I@3}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r39.4<0;0>:d      576:w              
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22804500           {ExBSO,A@2,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.2<0;0>:d      576:w              
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r39.0<0;0>:d      576:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r38.6<0;0>:d      576:w              
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r38.4<0;0>:d      576:w               {$4.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r38.2<0;0>:d      576:w               {$5.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r38.0<0;0>:d      576:w               {$6.src}
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r37.6<0;0>:d      576:w               {$7.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r21      r4      null:0  a0.0        0x22100500           {ExBSO,A@5,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r5      null:0  a0.0        0x22100500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r37.4<0;0>:d      576:w              
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r37.2<0;0>:d      576:w               {$9.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r37.0<0;0>:d      576:w               {$10.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        send.ugm (8|M0)          r26      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r36.6<0;0>:d      576:w              
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r36.4<0;0>:d      576:w               {$12.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r36.2<0;0>:d      576:w               {$13.src}
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r36.0<0;0>:d      576:w               {$14.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r35.6<0;0>:d      576:w               {$15.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$11.src}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r29      r15     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r17     null:0  a0.0        0x22100500           {ExBSO,A@4,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r35.4<0;0>:d      576:w              
        mad (8|M0)               r17.0<1>:d    acc0.0<1;0>:d     r35.2<0;0>:d      576:w               {$2.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$0.src}
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r35.0<0;0>:d      576:w              
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r34.6<0;0>:d      576:w               {$5.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r34.4<0;0>:d      576:w               {$6.src}
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.1<0;1,0>:ud    0x47:uw             
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$11,$12)                
        dpas.8x8 (8|M0)          r40:f         r40:f             r6:hf             r18.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r18      r15     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r34.3<0;0>:d      576:w              
        send.ugm (8|M0)          r19      r17     null:0  a0.0        0x22100500           {ExBSO,A@6,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$7.src}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22100500           {ExBSO,A@6,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r21      r5      null:0  a0.0        0x22100500           {ExBSO,A@5,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22100500           {ExBSO,A@4,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r34.2<0;0>:d      576:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r34.1<0;0>:d      576:w               {$9.src}
        mad (8|M0)               r5.0<1>:d     acc0.0<1;0>:d     r39.5<0;0>:d      576:w               {$10.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r34.0<0;0>:d      576:w               {$11.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r3.7<0;0>:d       576:w               {$12.src}
        shl (8|M0)               r17.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r24      r17     null:0  a0.0        0x22100500           {ExBSO,A@5,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r3.6<0;0>:d       576:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r3.5<0;0>:d       576:w               {$14.src}
        shl (8|M0)               r17.0<1>:d    acc2.0<1;1,0>:d   2:w               {$13.src}
        sync.allwr                           ($0,$2,$13,$14,$15)                
        dpas.8x8 (8|M0)          r48:f         r48:f             r6:hf             r26.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r26      r5      null:0  a0.0        0x22100500           {ExBSO,A@6,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r14     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r15     null:0  a0.0        0x22100500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r3.4<0;0>:d       576:w              
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r3.3<0;0>:d       576:w               {$0.src}
        mad (8|M0)               acc0.0<1>:d   acc0.0<1;0>:d     r3.2<0;0>:d       576:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r5.0<1>:d     acc2.0<1;1,0>:d   2:w               {$15.src}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$4.src}
        send.ugm (8|M0)          r29      r17     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r5      null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$15)                
        dpas.8x8 (8|M0)          r56:f         r56:f             r6:hf             r18.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r64:f         r64:f             r6:hf             r26.0:hf         {$2}
(~f1.1) goto (8|M0)                          L2944                  L2944                
L2920:
(W)     add (1|M0)               r3.1<1>:d     r3.1<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L1280                                
L2944:
        join (8|M0)                          L14088                                
L2960:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r2.3<0;1,0>:d     0:w              
(W)     mul (1|M0)               r2.0<1>:d     r74.1<0;1,0>:d    0x9000:uw             
        shl (8|M0)               r80.0<1>:d    r78.0<1;1,0>:d    2:w               {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r2.3<0;1,0>:ud    0x1:uw             
        mov (8|M0)               r113.0<1>:f   r40.0<1;1,0>:f                   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$2.src}
        or (8|M0)                r22.0<1>:d    r2.0<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@3}
(f0.0)  goto (8|M0)                          L3168                  L3168                
L3056:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L3168                  L3168                
L3120:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r113.0<1>:f   r113.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
L3168:
        join (8|M0)                          L14088                                
L3184:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r39.3<0;1,0>:ud   r2.2<0;1,0>:ud  
        shl (8|M0)               r4.0<1>:d     r22.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (8|M0)          null     r4      r113:1  a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3536                  L3536                
L3256:
        mov (8|M0)               r112.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L3344                  L3344                
L3280:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L3344                  L3392                
L3344:
        join (8|M0)                          L3392                                
L3360:
        mad (8|M0)               r21.0<1>:d    r78.0<1;0>:d      r39.3<0;0>:d      1152:w              
        goto (8|M0)                          L3392                  L3480                
L3392:
        join (8|M0)                          L3480                                
L3408:
        mad (8|M0)               r21.0<1>:d    r78.0<1;0>:d      r39.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r112.0<1>:f   r112.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
L3480:
        join (8|M0)                          L3536                                
L3496:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r4.0<1>:d     r21.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r112:1  a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3536:
        join (8|M0)                          L14088                                
L3552:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L3880                  L3880                
L3584:
        mov (8|M0)               r111.0<1>:f   r42.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L3672                  L3672                
L3608:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L3672                  L3720                
L3672:
        join (8|M0)                          L3720                                
L3688:
        mad (8|M0)               r20.0<1>:d    r78.0<1;0>:d      r39.1<0;0>:d      1152:w              
        goto (8|M0)                          L3720                  L3816                
L3720:
        join (8|M0)                          L3816                                
L3736:
        mad (8|M0)               r20.0<1>:d    r78.0<1;0>:d      r39.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($11,$14)                
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r111.0<1>:f   r111.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$0.dst}
L3816:
        join (8|M0)                          L3880                                
L3832:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.src}
        shl (8|M0)               r4.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r111:1  a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3880:
        join (8|M0)                          L14088                                
L3896:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4232                  L4232                
L3928:
        mov (8|M0)               r110.0<1>:f   r43.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4016                  L4016                
L3952:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L4016                  L4064                
L4016:
        join (8|M0)                          L4064                                
L4032:
        mad (8|M0)               r19.0<1>:d    r78.0<1;0>:d      r38.7<0;0>:d      1152:w              
        goto (8|M0)                          L4064                  L4160                
L4064:
        join (8|M0)                          L4160                                
L4080:
        mad (8|M0)               r19.0<1>:d    r78.0<1;0>:d      r38.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$11,$14)                
        shl (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r110.0<1>:f   r110.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
L4160:
        join (8|M0)                          L4232                                
L4176:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$14)                
        shl (8|M0)               r4.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r110:1  a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4232:
        join (8|M0)                          L14088                                
L4248:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4584                  L4584                
L4280:
        mov (8|M0)               r109.0<1>:f   r44.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4368                  L4368                
L4304:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L4368                  L4416                
L4368:
        join (8|M0)                          L4416                                
L4384:
        mad (8|M0)               r18.0<1>:d    r78.0<1;0>:d      r38.5<0;0>:d      1152:w              
        goto (8|M0)                          L4416                  L4512                
L4416:
        join (8|M0)                          L4512                                
L4432:
        mad (8|M0)               r18.0<1>:d    r78.0<1;0>:d      r38.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$11,$14)                
        shl (8|M0)               r4.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$8.dst}
L4512:
        join (8|M0)                          L4584                                
L4528:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$14)                
        shl (8|M0)               r4.0<1>:d     r18.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r109:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4584:
        join (8|M0)                          L14088                                
L4600:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r38.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4936                  L4936                
L4632:
        mov (8|M0)               r108.0<1>:f   r45.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L4720                  L4720                
L4656:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L4720                  L4768                
L4720:
        join (8|M0)                          L4768                                
L4736:
        mad (8|M0)               r17.0<1>:d    r78.0<1;0>:d      r38.3<0;0>:d      1152:w              
        goto (8|M0)                          L4768                  L4864                
L4768:
        join (8|M0)                          L4864                                
L4784:
        mad (8|M0)               r17.0<1>:d    r78.0<1;0>:d      r38.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$9,$11,$14)                
        shl (8|M0)               r4.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$12.dst}
L4864:
        join (8|M0)                          L4936                                
L4880:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$9,$14)                
        shl (8|M0)               r4.0<1>:d     r17.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r108:1  a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4936:
        join (8|M0)                          L14088                                
L4952:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r38.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5288                  L5288                
L4984:
        mov (8|M0)               r107.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5072                  L5072                
L5008:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5072                  L5120                
L5072:
        join (8|M0)                          L5120                                
L5088:
        mad (8|M0)               r16.0<1>:d    r78.0<1;0>:d      r38.1<0;0>:d      1152:w              
        goto (8|M0)                          L5120                  L5216                
L5120:
        join (8|M0)                          L5216                                
L5136:
        mad (8|M0)               r16.0<1>:d    r78.0<1;0>:d      r38.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$9,$11,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r107.0<1>:f   r107.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$0.dst}
L5216:
        join (8|M0)                          L5288                                
L5232:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$6,$9,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r16.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r107:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5288:
        join (8|M0)                          L14088                                
L5304:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5640                  L5640                
L5336:
        mov (8|M0)               r106.0<1>:f   r47.0<1;1,0>:f                   {Compacted}
(f0.0)  goto (8|M0)                          L5424                  L5424                
L5360:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5424                  L5472                
L5424:
        join (8|M0)                          L5472                                
L5440:
        mad (8|M0)               r15.0<1>:d    r78.0<1;0>:d      r37.7<0;0>:d      1152:w              
        goto (8|M0)                          L5472                  L5568                
L5472:
        join (8|M0)                          L5568                                
L5488:
        mad (8|M0)               r15.0<1>:d    r78.0<1;0>:d      r37.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$9,$11,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r106.0<1>:f   r106.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$7.dst}
L5568:
        join (8|M0)                          L5640                                
L5584:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$9,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r15.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r106:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5640:
        join (8|M0)                          L14088                                
L5656:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5992                  L5992                
L5688:
        mov (8|M0)               r105.0<1>:f   r48.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L5776                  L5776                
L5712:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L5776                  L5824                
L5776:
        join (8|M0)                          L5824                                
L5792:
        mad (8|M0)               r14.0<1>:d    r78.0<1;0>:d      r37.5<0;0>:d      1152:w              
        goto (8|M0)                          L5824                  L5920                
L5824:
        join (8|M0)                          L5920                                
L5840:
        mad (8|M0)               r14.0<1>:d    r78.0<1;0>:d      r37.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$8,$9,$11,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r105.0<1>:f   r105.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$12.dst}
L5920:
        join (8|M0)                          L5992                                
L5936:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$8,$9,$13,$14)                
        shl (8|M0)               r4.0<1>:d     r14.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r105:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5992:
        join (8|M0)                          L14088                                
L6008:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6344                  L6344                
L6040:
        mov (8|M0)               r104.0<1>:f   r49.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L6128                  L6128                
L6064:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L6128                  L6176                
L6128:
        join (8|M0)                          L6176                                
L6144:
        mad (8|M0)               r13.0<1>:d    r78.0<1;0>:d      r37.3<0;0>:d      1152:w              
        goto (8|M0)                          L6176                  L6272                
L6176:
        join (8|M0)                          L6272                                
L6192:
        mad (8|M0)               r13.0<1>:d    r78.0<1;0>:d      r37.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r104.0<1>:f   r104.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
L6272:
        join (8|M0)                          L6344                                
L6288:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$8,$9,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r13.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r104:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6344:
        join (8|M0)                          L14088                                
L6360:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6696                  L6696                
L6392:
        mov (8|M0)               r103.0<1>:f   r50.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L6480                  L6480                
L6416:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L6480                  L6528                
L6480:
        join (8|M0)                          L6528                                
L6496:
        mad (8|M0)               r12.0<1>:d    r78.0<1;0>:d      r37.1<0;0>:d      1152:w              
        goto (8|M0)                          L6528                  L6624                
L6528:
        join (8|M0)                          L6624                                
L6544:
        mad (8|M0)               r12.0<1>:d    r78.0<1;0>:d      r37.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$12.dst}
L6624:
        join (8|M0)                          L6696                                
L6640:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($1,$4,$6,$7,$8,$9,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r12.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r103:1  a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6696:
        join (8|M0)                          L14088                                
L6712:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7048                  L7048                
L6744:
        mov (8|M0)               r102.0<1>:f   r51.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L6832                  L6832                
L6768:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L6832                  L6880                
L6832:
        join (8|M0)                          L6880                                
L6848:
        mad (8|M0)               r11.0<1>:d    r78.0<1;0>:d      r36.7<0;0>:d      1152:w              
        goto (8|M0)                          L6880                  L6976                
L6880:
        join (8|M0)                          L6976                                
L6896:
        mad (8|M0)               r11.0<1>:d    r78.0<1;0>:d      r36.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$9,$11,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
L6976:
        join (8|M0)                          L7048                                
L6992:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$9,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r11.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r102:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7048:
        join (8|M0)                          L14088                                
L7064:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7400                  L7400                
L7096:
        mov (8|M0)               r101.0<1>:f   r52.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L7184                  L7184                
L7120:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7184                  L7232                
L7184:
        join (8|M0)                          L7232                                
L7200:
        mad (8|M0)               r10.0<1>:d    r78.0<1;0>:d      r36.5<0;0>:d      1152:w              
        goto (8|M0)                          L7232                  L7328                
L7232:
        join (8|M0)                          L7328                                
L7248:
        mad (8|M0)               r10.0<1>:d    r78.0<1;0>:d      r36.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
L7328:
        join (8|M0)                          L7400                                
L7344:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$6,$7,$8,$9,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r101:1  a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7400:
        join (8|M0)                          L14088                                
L7416:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7752                  L7752                
L7448:
        mov (8|M0)               r100.0<1>:f   r53.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L7536                  L7536                
L7472:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7536                  L7584                
L7536:
        join (8|M0)                          L7584                                
L7552:
        mad (8|M0)               r9.0<1>:d     r78.0<1;0>:d      r36.3<0;0>:d      1152:w              
        goto (8|M0)                          L7584                  L7680                
L7584:
        join (8|M0)                          L7680                                
L7600:
        mad (8|M0)               r9.0<1>:d     r78.0<1;0>:d      r36.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
L7680:
        join (8|M0)                          L7752                                
L7696:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r100:1  a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7752:
        join (8|M0)                          L14088                                
L7768:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8104                  L8104                
L7800:
        mov (8|M0)               r99.0<1>:f    r54.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L7888                  L7888                
L7824:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L7888                  L7936                
L7888:
        join (8|M0)                          L7936                                
L7904:
        mad (8|M0)               r8.0<1>:d     r78.0<1;0>:d      r36.1<0;0>:d      1152:w              
        goto (8|M0)                          L7936                  L8032                
L7936:
        join (8|M0)                          L8032                                
L7952:
        mad (8|M0)               r8.0<1>:d     r78.0<1;0>:d      r36.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$2.dst}
L8032:
        join (8|M0)                          L8104                                
L8048:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r99:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8104:
        join (8|M0)                          L14088                                
L8120:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8456                  L8456                
L8152:
        mov (8|M0)               r98.0<1>:f    r55.0<1;1,0>:f                   {Compacted,$3.dst}
(f0.0)  goto (8|M0)                          L8240                  L8240                
L8176:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8240                  L8288                
L8240:
        join (8|M0)                          L8288                                
L8256:
        mad (8|M0)               r7.0<1>:d     r78.0<1;0>:d      r35.7<0;0>:d      1152:w              
        goto (8|M0)                          L8288                  L8384                
L8288:
        join (8|M0)                          L8384                                
L8304:
        mad (8|M0)               r7.0<1>:d     r78.0<1;0>:d      r35.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$1.dst}
L8384:
        join (8|M0)                          L8456                                
L8400:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r98:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8456:
        join (8|M0)                          L14088                                
L8472:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8808                  L8808                
L8504:
        mov (8|M0)               r97.0<1>:f    r56.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L8592                  L8592                
L8528:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8592                  L8640                
L8592:
        join (8|M0)                          L8640                                
L8608:
(W)     mul (1|M0)               r2.0<1>:d     r35.5<0;1,0>:d    1152:w               {Compacted}
        or (8|M0)                r6.0<1>:d     r2.0<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@1}
        goto (8|M0)                          L8640                  L8736                
L8640:
        join (8|M0)                          L8736                                
L8656:
(W)     mul (1|M0)               r2.0<1>:d     r35.5<0;1,0>:d    1152:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        or (8|M0)                r6.0<1>:d     r2.0<0;1,0>:d     r78.0<1;1,0>:d   {Compacted,I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$13.dst}
L8736:
        join (8|M0)                          L8808                                
L8752:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r97:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8808:
        join (8|M0)                          L14088                                
L8824:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9160                  L9160                
L8856:
        mov (8|M0)               r96.0<1>:f    r57.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L8944                  L8944                
L8880:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L8944                  L8992                
L8944:
        join (8|M0)                          L8992                                
L8960:
        mad (8|M0)               r127.0<1>:d   r78.0<1;0>:d      r35.3<0;0>:d      1152:w              
        goto (8|M0)                          L8992                  L9088                
L8992:
        join (8|M0)                          L9088                                
L9008:
        mad (8|M0)               r127.0<1>:d   r78.0<1;0>:d      r35.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r127.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$15.dst}
L9088:
        join (8|M0)                          L9160                                
L9104:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r127.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r96:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9160:
        join (8|M0)                          L14088                                
L9176:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9512                  L9512                
L9208:
        mov (8|M0)               r95.0<1>:f    r58.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L9296                  L9296                
L9232:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L9296                  L9344                
L9296:
        join (8|M0)                          L9344                                
L9312:
        mad (8|M0)               r126.0<1>:d   r78.0<1;0>:d      r35.1<0;0>:d      1152:w              
        goto (8|M0)                          L9344                  L9440                
L9344:
        join (8|M0)                          L9440                                
L9360:
        mad (8|M0)               r126.0<1>:d   r78.0<1;0>:d      r35.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$12.dst}
L9440:
        join (8|M0)                          L9512                                
L9456:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r95:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9512:
        join (8|M0)                          L14088                                
L9528:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r34.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9864                  L9864                
L9560:
        mov (8|M0)               r93.0<1>:f    r59.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L9648                  L9648                
L9584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L9648                  L9696                
L9648:
        join (8|M0)                          L9696                                
L9664:
        mad (8|M0)               r125.0<1>:d   r78.0<1;0>:d      r34.7<0;0>:d      1152:w              
        goto (8|M0)                          L9696                  L9792                
L9696:
        join (8|M0)                          L9792                                
L9712:
        mad (8|M0)               r125.0<1>:d   r78.0<1;0>:d      r34.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r125.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$3.dst}
L9792:
        join (8|M0)                          L9864                                
L9808:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r125.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r93:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9864:
        join (8|M0)                          L14088                                
L9880:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r34.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L10216                  L10216                
L9912:
        mov (8|M0)               r92.0<1>:f    r60.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L10000                  L10000                
L9936:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10000                  L10048                
L10000:
        join (8|M0)                          L10048                                
L10016:
        mad (8|M0)               r124.0<1>:d   r78.0<1;0>:d      r34.5<0;0>:d      1152:w              
        goto (8|M0)                          L10048                  L10144                
L10048:
        join (8|M0)                          L10144                                
L10064:
        mad (8|M0)               r124.0<1>:d   r78.0<1;0>:d      r34.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r124.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$14.dst}
L10144:
        join (8|M0)                          L10216                                
L10160:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r124.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r92:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10216:
        join (8|M0)                          L14088                                
L10232:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r39.6<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L10568                  L10568                
L10264:
        mov (8|M0)               r91.0<1>:f    r61.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L10352                  L10352                
L10288:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10352                  L10400                
L10352:
        join (8|M0)                          L10400                                
L10368:
        mad (8|M0)               r123.0<1>:d   r78.0<1;0>:d      r39.6<0;0>:d      1152:w              
        goto (8|M0)                          L10400                  L10496                
L10400:
        join (8|M0)                          L10496                                
L10416:
        mad (8|M0)               r123.0<1>:d   r78.0<1;0>:d      r39.6<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$9.dst}
L10496:
        join (8|M0)                          L10568                                
L10512:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r123.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r91:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10568:
        join (8|M0)                          L14088                                
L10584:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r39.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L10920                  L10920                
L10616:
        mov (8|M0)               r90.0<1>:f    r62.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L10704                  L10704                
L10640:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L10704                  L10752                
L10704:
        join (8|M0)                          L10752                                
L10720:
        mad (8|M0)               r122.0<1>:d   r78.0<1;0>:d      r39.7<0;0>:d      1152:w              
        goto (8|M0)                          L10752                  L10848                
L10752:
        join (8|M0)                          L10848                                
L10768:
        mad (8|M0)               r122.0<1>:d   r78.0<1;0>:d      r39.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$8.dst}
L10848:
        join (8|M0)                          L10920                                
L10864:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r122.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r90:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10920:
        join (8|M0)                          L14088                                
L10936:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11272                  L11272                
L10968:
        mov (8|M0)               r89.0<1>:f    r63.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L11056                  L11056                
L10992:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11056                  L11104                
L11056:
        join (8|M0)                          L11104                                
L11072:
        mad (8|M0)               r121.0<1>:d   r78.0<1;0>:d      r73.0<0;0>:d      1152:w              
        goto (8|M0)                          L11104                  L11200                
L11104:
        join (8|M0)                          L11200                                
L11120:
        mad (8|M0)               r121.0<1>:d   r78.0<1;0>:d      r73.0<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$0.dst}
L11200:
        join (8|M0)                          L11272                                
L11216:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r121.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r89:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11272:
        join (8|M0)                          L14088                                
L11288:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.1<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L11624                  L11624                
L11320:
        mov (8|M0)               r88.0<1>:f    r64.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L11408                  L11408                
L11344:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11408                  L11456                
L11408:
        join (8|M0)                          L11456                                
L11424:
        mad (8|M0)               r120.0<1>:d   r78.0<1;0>:d      r73.1<0;0>:d      1152:w              
        goto (8|M0)                          L11456                  L11552                
L11456:
        join (8|M0)                          L11552                                
L11472:
        mad (8|M0)               r120.0<1>:d   r78.0<1;0>:d      r73.1<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$10.dst}
L11552:
        join (8|M0)                          L11624                                
L11568:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r88:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11624:
        join (8|M0)                          L14088                                
L11640:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.2<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L11976                  L11976                
L11672:
        mov (8|M0)               r87.0<1>:f    r65.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L11760                  L11760                
L11696:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L11760                  L11808                
L11760:
        join (8|M0)                          L11808                                
L11776:
        mad (8|M0)               r119.0<1>:d   r78.0<1;0>:d      r73.2<0;0>:d      1152:w              
        goto (8|M0)                          L11808                  L11904                
L11808:
        join (8|M0)                          L11904                                
L11824:
        mad (8|M0)               r119.0<1>:d   r78.0<1;0>:d      r73.2<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$11.dst}
L11904:
        join (8|M0)                          L11976                                
L11920:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r119.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r87:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11976:
        join (8|M0)                          L14088                                
L11992:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.3<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L12328                  L12328                
L12024:
        mov (8|M0)               r86.0<1>:f    r66.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L12112                  L12112                
L12048:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L12112                  L12160                
L12112:
        join (8|M0)                          L12160                                
L12128:
        mad (8|M0)               r118.0<1>:d   r78.0<1;0>:d      r73.3<0;0>:d      1152:w              
        goto (8|M0)                          L12160                  L12256                
L12160:
        join (8|M0)                          L12256                                
L12176:
        mad (8|M0)               r118.0<1>:d   r78.0<1;0>:d      r73.3<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r86.0<1>:f    r86.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$6.dst}
L12256:
        join (8|M0)                          L12328                                
L12272:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r118.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r86:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12328:
        join (8|M0)                          L14088                                
L12344:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.4<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L12680                  L12680                
L12376:
        mov (8|M0)               r85.0<1>:f    r67.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L12464                  L12464                
L12400:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L12464                  L12512                
L12464:
        join (8|M0)                          L12512                                
L12480:
        mad (8|M0)               r117.0<1>:d   r78.0<1;0>:d      r73.4<0;0>:d      1152:w              
        goto (8|M0)                          L12512                  L12608                
L12512:
        join (8|M0)                          L12608                                
L12528:
        mad (8|M0)               r117.0<1>:d   r78.0<1;0>:d      r73.4<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r117.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r85.0<1>:f    r85.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$4.dst}
L12608:
        join (8|M0)                          L12680                                
L12624:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r117.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r85:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12680:
        join (8|M0)                          L14088                                
L12696:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.5<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L13032                  L13032                
L12728:
        mov (8|M0)               r84.0<1>:f    r68.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L12816                  L12816                
L12752:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L12816                  L12864                
L12816:
        join (8|M0)                          L12864                                
L12832:
        mad (8|M0)               r116.0<1>:d   r78.0<1;0>:d      r73.5<0;0>:d      1152:w              
        goto (8|M0)                          L12864                  L12960                
L12864:
        join (8|M0)                          L12960                                
L12880:
        mad (8|M0)               r116.0<1>:d   r78.0<1;0>:d      r73.5<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r116.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r84.0<1>:f    r84.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$7.dst}
L12960:
        join (8|M0)                          L13032                                
L12976:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r116.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r84:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13032:
        join (8|M0)                          L14088                                
L13048:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r73.6<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L13384                  L13384                
L13080:
        mov (8|M0)               r83.0<1>:f    r69.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L13168                  L13168                
L13104:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13168                  L13216                
L13168:
        join (8|M0)                          L13216                                
L13184:
        mad (8|M0)               r115.0<1>:d   r78.0<1;0>:d      r73.6<0;0>:d      1152:w              
        goto (8|M0)                          L13216                  L13312                
L13216:
        join (8|M0)                          L13312                                
L13232:
        mad (8|M0)               r115.0<1>:d   r78.0<1;0>:d      r73.6<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r115.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r83.0<1>:f    r83.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$5.dst}
L13312:
        join (8|M0)                          L13384                                
L13328:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r115.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r83:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13384:
        join (8|M0)                          L14088                                
L13400:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r73.7<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L13736                  L13736                
L13432:
        mov (8|M0)               r82.0<1>:f    r70.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L13520                  L13520                
L13456:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13520                  L13568                
L13520:
        join (8|M0)                          L13568                                
L13536:
        mad (8|M0)               r114.0<1>:d   r78.0<1;0>:d      r73.7<0;0>:d      1152:w              
        goto (8|M0)                          L13568                  L13664                
L13568:
        join (8|M0)                          L13664                                
L13584:
        mad (8|M0)               r114.0<1>:d   r78.0<1;0>:d      r73.7<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r82.0<1>:f    r82.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$2.dst}
L13664:
        join (8|M0)                          L13736                                
L13680:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r114.0<1;1,0>:d   2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r82:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13736:
        join (8|M0)                          L14088                                
L13752:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r74.0<0;1,0>:ud   r2.2<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L14088                  L14088                
L13784:
        mov (8|M0)               r81.0<1>:f    r71.0<1;1,0>:f                   {Compacted,$2.dst}
(f0.0)  goto (8|M0)                          L13872                  L13872                
L13808:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r4       r80     null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,F@1}
(f0.1)  goto (8|M0)                          L13872                  L13920                
L13872:
        join (8|M0)                          L13920                                
L13888:
        mad (8|M0)               r94.0<1>:d    r78.0<1;0>:d      r74.0<0;0>:d      1152:w              
        goto (8|M0)                          L13920                  L14016                
L13920:
        join (8|M0)                          L14016                                
L13936:
        mad (8|M0)               r94.0<1>:d    r78.0<1;0>:d      r74.0<0;0>:d      1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        sync.allrd                           null                            
        shl (8|M0)               r4.0<1>:d     r94.0<1;1,0>:d    2:w               {Compacted,A@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r81.0<1>:f    r81.0<1;1,0>:f    r5.0<1;1,0>:f    {Compacted,$1.dst}
L14016:
        join (8|M0)                          L14088                                
L14032:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     r94.0<1;1,0>:d    2:w               {Compacted,$11.src}
        send.ugm (8|M0)          null     r4      r81:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14088:
        join (8|M0)                          L14104                                
L14104:
(W)     mov (8|M0)               r127.0<1>:f   r72.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14128:
(W)     mov (8|M0)              null<1>:ud    0xD374A276:ud                             
(W)     mov (8|M0)              null<1>:ud    0x3FB41428:ud                             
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
