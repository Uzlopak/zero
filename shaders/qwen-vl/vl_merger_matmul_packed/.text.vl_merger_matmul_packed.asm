L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r17.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {A@1}
(W)     shl (1|M0)               r35.0<1>:d    r17.6<0;1,0>:d    5:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.3<1>:d     r17.1<0;1,0>:d    7:w               {$0.dst}
(W)     shl (1|M0)               r4.0<1>:d     r17.8<0;1,0>:ub   3:w              
        mov (8|M0)               r34.0<1>:d    r3.0<1;1,0>:w                    {I@4}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<0;1,0>:ud   r1.6<0;1,0>:ud   {I@4}
        add3 (8|M0)              r42.0<1>:d    r2.3<0;0>:d       r4.0<0;0>:d       r34.0<1>:d       {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r42.0<1;1,0>:ud   r1.7<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8104                  L8104                
L232:
(W)     add (1|M0)               r2.3<1>:d     r1.6<0;1,0>:d     -1:w              
(W)     add (1|M0)               r35.1<1>:d    r35.0<0;1,0>:d    24:w               {Compacted}
(W)     add (1|M0)               r35.4<1>:d    r35.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r35.6<1>:d    r35.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r36.0<1>:d    r35.0<0;1,0>:d    3:w               {Compacted}
(W)     add (1|M0)               r36.1<1>:d    r35.0<0;1,0>:d    4:w               {Compacted}
(W)     add (1|M0)               r36.2<1>:d    r35.0<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r36.3<1>:d    r35.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r36.4<1>:d    r35.0<0;1,0>:d    7:w               {Compacted}
(W)     add (1|M0)               r36.5<1>:d    r35.0<0;1,0>:d    8:w               {Compacted}
(W)     add (1|M0)               r36.6<1>:d    r35.0<0;1,0>:d    9:w               {Compacted}
(W)     add (1|M0)               r36.7<1>:d    r35.0<0;1,0>:d    10:w               {Compacted}
(W)     add (1|M0)               r37.0<1>:d    r35.0<0;1,0>:d    11:w               {Compacted}
(W)     add (1|M0)               r37.1<1>:d    r35.0<0;1,0>:d    12:w               {Compacted}
(W)     add (1|M0)               r37.2<1>:d    r35.0<0;1,0>:d    13:w               {Compacted}
(W)     add (1|M0)               r37.3<1>:d    r35.0<0;1,0>:d    14:w               {Compacted}
(W)     add (1|M0)               r37.4<1>:d    r35.0<0;1,0>:d    15:w               {Compacted}
(W)     add (1|M0)               r37.5<1>:d    r35.0<0;1,0>:d    16:w               {Compacted}
(W)     add (1|M0)               r37.6<1>:d    r35.0<0;1,0>:d    17:w               {Compacted}
(W)     add (1|M0)               r37.7<1>:d    r35.0<0;1,0>:d    18:w               {Compacted}
(W)     add (1|M0)               r40.0<1>:d    r35.0<0;1,0>:d    19:w               {Compacted}
(W)     add (1|M0)               r40.1<1>:d    r35.0<0;1,0>:d    20:w               {Compacted}
(W)     add (1|M0)               r40.2<1>:d    r35.0<0;1,0>:d    21:w               {Compacted}
(W)     add (1|M0)               r40.3<1>:d    r35.0<0;1,0>:d    22:w               {Compacted}
(W)     add (1|M0)               r40.4<1>:d    r35.0<0;1,0>:d    23:w               {Compacted}
(W)     add (1|M0)               r40.5<1>:d    r35.0<0;1,0>:d    25:w               {Compacted}
(W)     add (1|M0)               r40.6<1>:d    r35.0<0;1,0>:d    26:w               {Compacted}
(W)     add (1|M0)               r40.7<1>:d    r35.0<0;1,0>:d    27:w               {Compacted}
(W)     add (1|M0)               r41.0<1>:d    r35.0<0;1,0>:d    28:w               {Compacted}
(W)     add (1|M0)               r41.1<1>:d    r35.0<0;1,0>:d    29:w               {Compacted}
(W)     add (1|M0)               r41.2<1>:d    r35.0<0;1,0>:d    30:w               {Compacted}
(W)     add (1|M0)               r41.3<1>:d    r35.0<0;1,0>:d    31:w               {Compacted}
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
(W)     mov (1|M0)               r41.4<1>:d    0:w                              
(W)     sel (1|M0)    (lt)f0.0   r35.3<1>:ud   r35.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.2<1>:ud   r35.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.5<1>:ud   r35.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r35.7<1>:ud   r35.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.0<1>:ud   r36.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.1<1>:ud   r36.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.2<1>:ud   r36.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.3<1>:ud   r36.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.4<1>:ud   r36.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.5<1>:ud   r36.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.6<1>:ud   r36.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r38.7<1>:ud   r36.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.0<1>:ud   r37.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.1<1>:ud   r37.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.2<1>:ud   r37.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.3<1>:ud   r37.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.4<1>:ud   r37.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.5<1>:ud   r37.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.6<1>:ud   r37.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r39.7<1>:ud   r37.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.0<1>:ud   r40.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.1<1>:ud   r40.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.2<1>:ud   r40.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.3<1>:ud   r40.3<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.4<1>:ud   r40.4<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.5<1>:ud   r40.5<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.6<1>:ud   r40.6<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r43.7<1>:ud   r40.7<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r46.0<1>:ud   r41.0<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r46.1<1>:ud   r41.1<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r46.2<1>:ud   r41.2<0;1,0>:ud   r2.3<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r46.3<1>:ud   r41.3<0;1,0>:ud   r2.3<0;1,0>:ud  
L1280:
(W)     shl (1|M0)               r2.3<1>:d     r41.4<0;1,0>:d    3:w              
(W)     shl (1|M0)               r4.0<1>:d     r41.4<0;1,0>:d    5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r34.0<1;1,0>:d   {I@3}
        mad (8|M0)               r3.0<1>:d     r4.0<0;0>:d       r42.0<1;0>:d      9216:w               {I@3}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r35.3<0;0>:d      2304:w              
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r5       r3      null:0  a0.0        0x22804500           {ExBSO,A@2,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r35.5<0;0>:d      2304:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r35.7<0;0>:d      2304:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r18      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r15     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r20      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r38.0<0;0>:d      2304:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r38.1<0;0>:d      2304:w               {$4.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r38.2<0;0>:d      2304:w               {$5.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r38.3<0;0>:d      2304:w               {$6.src}
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r38.4<0;0>:d      2304:w               {$7.src}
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
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r38.5<0;0>:d      2304:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r38.6<0;0>:d      2304:w               {$9.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r38.7<0;0>:d      2304:w               {$10.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@3}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@3}
        send.ugm (8|M0)          r26      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.0<0;0>:d      2304:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r39.1<0;0>:d      2304:w               {$12.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r39.2<0;0>:d      2304:w               {$13.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r39.3<0;0>:d      2304:w               {$14.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r39.4<0;0>:d      2304:w               {$15.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$11.src}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r29      r15     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r16     null:0  a0.0        0x22100500           {ExBSO,A@4,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r14     null:0  a0.0        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.5<0;0>:d      2304:w              
        mad (8|M0)               r16.0<1>:d    acc0.0<1;0>:d     r39.6<0;0>:d      2304:w               {$3.src}
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$0.src}
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r39.7<0;0>:d      2304:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r43.0<0;0>:d      2304:w               {$5.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.1<0;0>:d      2304:w               {$6.src}
        shl (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.4<0;1,0>:ud   0x11F:uw             
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($4,$5,$6,$7,$8,$9,$10,$11,$12)                
        dpas.8x8 (8|M0)          r72:f         r72:f             r5:hf             r18.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r18      r15     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r43.2<0;0>:d      2304:w              
        send.ugm (8|M0)          r19      r16     null:0  a0.0        0x22100500           {ExBSO,A@6,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r15.0<1>:d    acc2.0<1;1,0>:d   2:w               {$7.src}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22100500           {ExBSO,A@6,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r21      r3      null:0  a0.0        0x22100500           {ExBSO,A@5,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r22      r14     null:0  a0.0        0x22100500           {ExBSO,A@4,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r43.3<0;0>:d      2304:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r43.4<0;0>:d      2304:w               {$9.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r35.2<0;0>:d      2304:w               {$10.src}
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r43.5<0;0>:d      2304:w               {$11.src}
        mad (8|M0)               r15.0<1>:d    acc0.0<1;0>:d     r43.6<0;0>:d      2304:w               {$12.src}
        shl (8|M0)               r16.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r24      r16     null:0  a0.0        0x22100500           {ExBSO,A@5,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r43.7<0;0>:d      2304:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r46.0<0;0>:d      2304:w               {$14.src}
        shl (8|M0)               r16.0<1>:d    acc2.0<1;1,0>:d   2:w               {$13.src}
        sync.allwr                           ($0,$3,$13,$14,$15)                
        dpas.8x8 (8|M0)          r64:f         r64:f             r5:hf             r26.0:hf         {$2}
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r26      r3      null:0  a0.0        0x22100500           {ExBSO,A@6,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r14     null:0  a0.0        0x22100500           {ExBSO,A@5,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r15     null:0  a0.0        0x22100500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r46.1<0;0>:d      2304:w              
        mad (8|M0)               r14.0<1>:d    acc0.0<1;0>:d     r46.2<0;0>:d      2304:w               {$0.src}
        mad (8|M0)               acc0.0<1>:d   acc0.0<1;0>:d     r46.3<0;0>:d      2304:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$15.src}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r15.0<1>:d    acc0.0<1;1,0>:d   2:w               {$4.src}
        send.ugm (8|M0)          r29      r16     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r14     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r15     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$15)                
        dpas.8x8 (8|M0)          r56:f         r56:f             r5:hf             r18.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r48:f         r48:f             r5:hf             r26.0:hf         {$3}
(~f1.1) goto (8|M0)                          L2960                  L2960                
L2928:
(W)     add (1|M0)               r41.4<1>:d    r41.4<0;1,0>:d    1:w              
(W)     jmpi                                 L1280                                
L2960:
        join (8|M0)                          L8104                                
L2976:
(W)     mul (1|M0)               acc0.0<1>:d   r35.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r35.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r35.4<0;1,0>:ud   r1.6<0;1,0>:ud  
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@3}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (8|M0)          null     r4      r72:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3192                  L3192                
L3096:
(W)     mul (1|M0)               acc0.0<1>:d   r35.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r35.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r73:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3192:
        join (8|M0)                          L8104                                
L3208:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r35.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L3344                  L3344                
L3240:
(W)     mul (1|M0)               acc0.0<1>:d   r35.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r35.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r74:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3344:
        join (8|M0)                          L8104                                
L3360:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L3488                  L3488                
L3392:
(W)     mul (1|M0)               acc0.0<1>:d   r36.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r36.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($10,$11)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r75:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3488:
        join (8|M0)                          L8104                                
L3504:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L3648                  L3648                
L3536:
(W)     mul (1|M0)               acc0.0<1>:d   r36.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($10,$11,$12)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r76:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3648:
        join (8|M0)                          L8104                                
L3664:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L3808                  L3808                
L3696:
(W)     mul (1|M0)               acc0.0<1>:d   r36.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($10,$11,$12,$13)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r77:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3808:
        join (8|M0)                          L8104                                
L3824:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L3968                  L3968                
L3856:
(W)     mul (1|M0)               acc0.0<1>:d   r36.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r78:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3968:
        join (8|M0)                          L8104                                
L3984:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r36.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4128                  L4128                
L4016:
(W)     mul (1|M0)               acc0.0<1>:d   r36.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r79:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4128:
        join (8|M0)                          L8104                                
L4144:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r36.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4296                  L4296                
L4176:
(W)     mul (1|M0)               acc0.0<1>:d   r36.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r64:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4296:
        join (8|M0)                          L8104                                
L4312:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r36.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4464                  L4464                
L4344:
(W)     mul (1|M0)               acc0.0<1>:d   r36.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r65:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4464:
        join (8|M0)                          L8104                                
L4480:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r36.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4632                  L4632                
L4512:
(W)     mul (1|M0)               acc0.0<1>:d   r36.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r36.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$4,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r66:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4632:
        join (8|M0)                          L8104                                
L4648:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4784                  L4784                
L4680:
(W)     mul (1|M0)               acc0.0<1>:d   r37.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r37.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$4,$5,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r67:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4784:
        join (8|M0)                          L8104                                
L4800:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4952                  L4952                
L4832:
(W)     mul (1|M0)               acc0.0<1>:d   r37.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r68:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4952:
        join (8|M0)                          L8104                                
L4968:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5120                  L5120                
L5000:
(W)     mul (1|M0)               acc0.0<1>:d   r37.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r69:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5120:
        join (8|M0)                          L8104                                
L5136:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5280                  L5280                
L5168:
(W)     mul (1|M0)               acc0.0<1>:d   r37.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        send.ugm (8|M0)          null     r4      r70:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5280:
        join (8|M0)                          L8104                                
L5296:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r37.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5448                  L5448                
L5328:
(W)     mul (1|M0)               acc0.0<1>:d   r37.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$2.dst}
        send.ugm (8|M0)          null     r4      r71:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5448:
        join (8|M0)                          L8104                                
L5464:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r37.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5616                  L5616                
L5496:
(W)     mul (1|M0)               acc0.0<1>:d   r37.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r56:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5616:
        join (8|M0)                          L8104                                
L5632:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r37.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5784                  L5784                
L5664:
(W)     mul (1|M0)               acc0.0<1>:d   r37.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r57:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5784:
        join (8|M0)                          L8104                                
L5800:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r37.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5952                  L5952                
L5832:
(W)     mul (1|M0)               acc0.0<1>:d   r37.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r37.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r58:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5952:
        join (8|M0)                          L8104                                
L5968:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r40.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6104                  L6104                
L6000:
(W)     mul (1|M0)               acc0.0<1>:d   r40.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r40.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r59:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6104:
        join (8|M0)                          L8104                                
L6120:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6272                  L6272                
L6152:
(W)     mul (1|M0)               acc0.0<1>:d   r40.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r60:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6272:
        join (8|M0)                          L8104                                
L6288:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6440                  L6440                
L6320:
(W)     mul (1|M0)               acc0.0<1>:d   r40.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r61:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6440:
        join (8|M0)                          L8104                                
L6456:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r40.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6608                  L6608                
L6488:
(W)     mul (1|M0)               acc0.0<1>:d   r40.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r62:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6608:
        join (8|M0)                          L8104                                
L6624:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r40.4<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6776                  L6776                
L6656:
(W)     mul (1|M0)               acc0.0<1>:d   r40.4<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.4<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r63:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6776:
        join (8|M0)                          L8104                                
L6792:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6944                  L6944                
L6824:
(W)     mul (1|M0)               acc0.0<1>:d   r35.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r35.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r48:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6944:
        join (8|M0)                          L8104                                
L6960:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r40.5<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7112                  L7112                
L6992:
(W)     mul (1|M0)               acc0.0<1>:d   r40.5<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.5<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r49:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7112:
        join (8|M0)                          L8104                                
L7128:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r40.6<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7280                  L7280                
L7160:
(W)     mul (1|M0)               acc0.0<1>:d   r40.6<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.6<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r50:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7280:
        join (8|M0)                          L8104                                
L7296:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r40.7<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7448                  L7448                
L7328:
(W)     mul (1|M0)               acc0.0<1>:d   r40.7<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r40.7<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r51:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7448:
        join (8|M0)                          L8104                                
L7464:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r41.0<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7600                  L7600                
L7496:
(W)     mul (1|M0)               acc0.0<1>:d   r41.0<0;1,0>:d    r1.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r3.0<1>:d     r41.0<0;1,0>:d    r1.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r52:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7600:
        join (8|M0)                          L8104                                
L7616:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r41.1<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7768                  L7768                
L7648:
(W)     mul (1|M0)               acc0.0<1>:d   r41.1<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r41.1<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r53:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7768:
        join (8|M0)                          L8104                                
L7784:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.2<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7936                  L7936                
L7816:
(W)     mul (1|M0)               acc0.0<1>:d   r41.2<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r41.2<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r54:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7936:
        join (8|M0)                          L8104                                
L7952:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.3<0;1,0>:ud   r1.6<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8104                  L8104                
L7984:
(W)     mul (1|M0)               acc0.0<1>:d   r41.3<0;1,0>:d    r1.14<0;1,0>:uw 
(W)     mach (1|M0)              r3.0<1>:d     r41.3<0;1,0>:d    r1.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r42.0<1;1,0>:d   {I@2}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$9.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r4      r55:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8104:
        join (8|M0)                          L8120                                
L8120:
(W)     mov (8|M0)               r127.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L8144:
(W)     mov (16|M0)              null<1>:ud    0xB8595955:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA9642202:ud                             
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
