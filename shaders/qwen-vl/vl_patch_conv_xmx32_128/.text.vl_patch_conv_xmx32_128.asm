L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r105.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r116.0<1>:d   r105.6<0;1,0>:d                  {A@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r116.1<1>:d   r116.0<0;1,0>:d   5:w               {Compacted,I@2}
(W)     shl (1|M0)               r2.5<1>:d     r105.1<0;1,0>:d   7:w               {$0.dst}
(W)     shl (1|M0)               r2.6<1>:d     r105.8<0;1,0>:ub  3:w              
        mov (8|M0)               r109.0<1>:d   r3.0<1;1,0>:w                    {I@4}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r116.1<0;1,0>:ud  r2.0<0;1,0>:ud   {I@4}
        add3 (8|M0)              r108.0<1>:d   r2.5<0;0>:d       r2.6<0;0>:d       r109.0<1>:d      {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.0<1;1,0>:ud  0x480:uw              {I@1}
(~f0.0) goto (8|M0)                          L7792                  L7792                
L248:
(W)     add (1|M0)               r2.5<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r115.7<1>:d   r116.1<0;1,0>:d   24:w              
(W)     add (1|M0)               r115.6<1>:d   r116.1<0;1,0>:d   1:w              
(W)     add (1|M0)               r115.5<1>:d   r116.1<0;1,0>:d   2:w              
(W)     add (1|M0)               r115.4<1>:d   r116.1<0;1,0>:d   3:w              
(W)     add (1|M0)               r115.3<1>:d   r116.1<0;1,0>:d   4:w              
(W)     add (1|M0)               r115.2<1>:d   r116.1<0;1,0>:d   5:w              
(W)     add (1|M0)               r115.1<1>:d   r116.1<0;1,0>:d   6:w               {Compacted}
(W)     add (1|M0)               r115.0<1>:d   r116.1<0;1,0>:d   7:w               {Compacted}
(W)     add (1|M0)               r114.7<1>:d   r116.1<0;1,0>:d   8:w              
(W)     add (1|M0)               r114.6<1>:d   r116.1<0;1,0>:d   9:w              
(W)     add (1|M0)               r114.5<1>:d   r116.1<0;1,0>:d   10:w              
(W)     add (1|M0)               r114.4<1>:d   r116.1<0;1,0>:d   11:w              
(W)     add (1|M0)               r114.3<1>:d   r116.1<0;1,0>:d   12:w              
(W)     add (1|M0)               r114.2<1>:d   r116.1<0;1,0>:d   13:w              
(W)     add (1|M0)               r114.1<1>:d   r116.1<0;1,0>:d   14:w               {Compacted}
(W)     add (1|M0)               r114.0<1>:d   r116.1<0;1,0>:d   15:w               {Compacted}
(W)     add (1|M0)               r113.7<1>:d   r116.1<0;1,0>:d   16:w              
(W)     add (1|M0)               r113.6<1>:d   r116.1<0;1,0>:d   17:w              
(W)     add (1|M0)               r113.5<1>:d   r116.1<0;1,0>:d   18:w              
(W)     add (1|M0)               r113.4<1>:d   r116.1<0;1,0>:d   19:w              
(W)     add (1|M0)               r113.3<1>:d   r116.1<0;1,0>:d   20:w              
(W)     add (1|M0)               r113.2<1>:d   r116.1<0;1,0>:d   21:w              
(W)     add (1|M0)               r113.1<1>:d   r116.1<0;1,0>:d   22:w               {Compacted}
(W)     add (1|M0)               r113.0<1>:d   r116.1<0;1,0>:d   23:w               {Compacted}
(W)     add (1|M0)               r112.7<1>:d   r116.1<0;1,0>:d   25:w              
(W)     add (1|M0)               r112.6<1>:d   r116.1<0;1,0>:d   26:w              
(W)     add (1|M0)               r112.5<1>:d   r116.1<0;1,0>:d   27:w              
(W)     add (1|M0)               r112.4<1>:d   r116.1<0;1,0>:d   28:w              
(W)     add (1|M0)               r112.3<1>:d   r116.1<0;1,0>:d   29:w              
(W)     add (1|M0)               r112.2<1>:d   r116.1<0;1,0>:d   30:w              
(W)     add (1|M0)               r112.1<1>:d   r116.1<0;1,0>:d   31:w               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r106.0<1>:d   0:w                              
(W)     sel (1|M0)    (lt)f0.0   r111.7<1>:ud  r116.1<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r115.7<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.6<1>:ud  r115.6<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.5<1>:ud  r115.5<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.4<1>:ud  r115.4<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.3<1>:ud  r115.3<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.2<1>:ud  r115.2<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.1<1>:ud  r115.1<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r115.0<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.7<1>:ud  r114.7<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.6<1>:ud  r114.6<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.5<1>:ud  r114.5<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.4<1>:ud  r114.4<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.3<1>:ud  r114.3<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.2<1>:ud  r114.2<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.1<1>:ud  r114.1<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r114.0<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.7<1>:ud  r113.7<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.6<1>:ud  r113.6<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.5<1>:ud  r113.5<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.4<1>:ud  r113.4<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.3<1>:ud  r113.3<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.2<1>:ud  r113.2<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.1<1>:ud  r113.1<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r113.0<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.7<1>:ud  r112.7<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.6<1>:ud  r112.6<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.5<1>:ud  r112.5<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.4<1>:ud  r112.4<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.3<1>:ud  r112.3<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.2<1>:ud  r112.2<0;1,0>:ud  r2.5<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r106.1<1>:ud  r112.1<0;1,0>:ud  r2.5<0;1,0>:ud  
L1736:
(W)     shl (1|M0)               r2.6<1>:d     r106.0<0;1,0>:d   5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        mad (8|M0)               r3.0<1>:d     r2.6<0;0>:d       r108.0<1;0>:d     1536:w               {I@2}
(W)     shl (1|M0)               r2.5<1>:d     r106.0<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.0<0;1,0>:ud  0x2F:uw             
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (8|M0)          r4       r3      null:0  a0.0        0x22804500           {ExBSO,A@3,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.5<0;1,0>:d     r109.0<1;1,0>:d  {I@3}
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r111.7<0;0>:d     384:w              
        send.ugm (8|M0)          r12      r3      null:0  a0.0        0x22804500           {ExBSO,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r111.6<0;0>:d     384:w              
        mad (8|M0)               r31.0<1>:d    acc0.0<1;0>:d     r111.5<0;0>:d     384:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r30.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r22      r21     null:0  a0.0        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r23      r30     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r31     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r111.4<0;0>:d     384:w              
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r111.3<0;0>:d     384:w               {$5.src}
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r111.2<0;0>:d     384:w               {$6.src}
        mad (8|M0)               r30.0<1>:d    acc0.0<1;0>:d     r111.1<0;0>:d     384:w               {$7.src}
        mad (8|M0)               r31.0<1>:d    acc0.0<1;0>:d     r111.0<0;0>:d     384:w               {$8.src}
        shl (8|M0)               r32.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r25      r32     null:0  a0.0        0x22100500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r26      r3      null:0  a0.0        0x22100500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r21     null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r30     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r29      r31     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r110.6<0;0>:d     384:w              
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r110.5<0;0>:d     384:w               {$11.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$10.src}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r34      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r21     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r110.7<0;0>:d     384:w              
        mad (8|M0)               r30.0<1>:d    acc0.0<1;0>:d     r110.4<0;0>:d     384:w               {$12.src}
        mad (8|M0)               r3.0<1>:d     acc0.0<1;0>:d     r110.1<0;0>:d     384:w               {$14.src}
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r110.0<0;0>:d     384:w               {$15.src}
        shl (8|M0)               r32.0<1>:d    acc2.0<1;1,0>:d   2:w               {$9.src}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r33      r32     null:0  a0.0        0x22100500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r30     null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r3      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r40      r21     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.4<0;0>:d     384:w              
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r107.3<0;0>:d     384:w               {$5.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
        dpas.8x8 (8|M0)          r41:f         r41:f             r4:hf             r22.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r49:f         r49:f             r12:hf            r22.0:hf         {$1}
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r110.3<0;0>:d     384:w              
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r110.2<0;0>:d     384:w               {$1.src}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r37      r22     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r38      r23     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.7<0;0>:d     384:w              
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r107.6<0;0>:d     384:w               {$6.src}
        shl (8|M0)               r24.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r107.5<0;0>:d     384:w               {$7.src}
        send.ugm (8|M0)          r25      r24     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.2<0;0>:d     384:w              
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r24.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        send.ugm (8|M0)          r28      r3      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r29      r21     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r26      r22     null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r23     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r24     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r112.0<0;0>:d     384:w              
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r106.7<0;0>:d     384:w               {$10.src}
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r107.1<0;0>:d     384:w               {$11.src}
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r107.0<0;0>:d     384:w               {$12.src}
        mad (8|M0)               r24.0<1>:d    acc0.0<1;0>:d     r106.6<0;0>:d     384:w               {$13.src}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$9.src}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r31      r22     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r32      r23     null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r106.5<0;0>:d     384:w              
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r106.4<0;0>:d     384:w               {$15.src}
        shl (8|M0)               r22.0<1>:d    acc2.0<1;1,0>:d   2:w               {$14.src}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.allwr                           ($0,$2,$3,$6,$7,$14,$15)                
        dpas.8x8 (8|M0)          r57:f         r57:f             r4:hf             r33.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r65:f         r65:f             r12:hf            r33.0:hf         {$2}
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r33      r3      null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r34      r21     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r24     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r106.3<0;0>:d     384:w              
        mad (8|M0)               r21.0<1>:d    acc0.0<1;0>:d     r106.2<0;0>:d     384:w               {$4.src}
        mad (8|M0)               acc0.0<1>:d   acc0.0<1;0>:d     r106.1<0;0>:d     384:w              
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w               {$0.src}
        shl (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r24.0<1>:d    acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r36      r22     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r37      r23     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r38      r3      null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r21     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r40      r24     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
        dpas.8x8 (8|M0)          r73:f         r73:f             r4:hf             r25.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r81:f         r81:f             r12:hf            r25.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r89:f         r89:f             r4:hf             r33.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r97:f         r97:f             r12:hf            r33.0:hf         {$3}
(~f1.1) goto (8|M0)                          L3496                  L3496                
L3472:
(W)     add (1|M0)               r106.0<1>:d   r106.0<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L1736                                
L3496:
        join (8|M0)                          L7792                                
L3512:
(W)     mul (1|M0)               r2.5<1>:d     r116.0<0;1,0>:d   0x9000:uw             
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.6<0;1,0>:ud  r2.0<0;1,0>:ud  
        or (8|M0)                acc0.0<1>:d   r2.5<0;1,0>:d     r108.0<1;1,0>:d  {I@3}
        add (8|M0)               r3.0<1>:f     r41.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$1.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w               {$3.src}
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3704                  L3704                
L3632:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.6<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        add (8|M0)               r3.0<1>:f     r42.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3704:
        join (8|M0)                          L7792                                
L3720:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r115.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L3832                  L3832                
L3752:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.5<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r3.0<1>:f     r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3832:
        join (8|M0)                          L7792                                
L3848:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r115.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L3968                  L3968                
L3880:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.4<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($11,$12)                
        add (8|M0)               r3.0<1>:f     r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3968:
        join (8|M0)                          L7792                                
L3984:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4104                  L4104                
L4016:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.3<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($11,$12,$13)                
        add (8|M0)               r3.0<1>:f     r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4104:
        join (8|M0)                          L7792                                
L4120:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4240                  L4240                
L4152:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.2<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($11,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4240:
        join (8|M0)                          L7792                                
L4256:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r115.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4376                  L4376                
L4288:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.1<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4376:
        join (8|M0)                          L7792                                
L4392:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r115.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4512                  L4512                
L4424:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.0<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r48.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,$10.src}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4512:
        join (8|M0)                          L7792                                
L4528:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4648                  L4648                
L4560:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.7<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r57.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4648:
        join (8|M0)                          L7792                                
L4664:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r114.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4784                  L4784                
L4696:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.6<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r58.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4784:
        join (8|M0)                          L7792                                
L4800:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4920                  L4920                
L4832:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.5<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r59.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4920:
        join (8|M0)                          L7792                                
L4936:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5056                  L5056                
L4968:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.4<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5056:
        join (8|M0)                          L7792                                
L5072:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5192                  L5192                
L5104:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.3<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5192:
        join (8|M0)                          L7792                                
L5208:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r114.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5328                  L5328                
L5240:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.2<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5328:
        join (8|M0)                          L7792                                
L5344:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5464                  L5464                
L5376:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.1<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5464:
        join (8|M0)                          L7792                                
L5480:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5600                  L5600                
L5512:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.0<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$2.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5600:
        join (8|M0)                          L7792                                
L5616:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r113.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5752                  L5752                
L5648:
(W)     mul (1|M0)               r2.5<1>:d     r113.7<0;1,0>:d   1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        or (8|M0)                acc0.0<1>:d   r2.5<0;1,0>:d     r108.0<1;1,0>:d  {I@2}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r73.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5752:
        join (8|M0)                          L7792                                
L5768:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5888                  L5888                
L5800:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.6<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r74.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5888:
        join (8|M0)                          L7792                                
L5904:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r113.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6024                  L6024                
L5936:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.5<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r75.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6024:
        join (8|M0)                          L7792                                
L6040:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6160                  L6160                
L6072:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.4<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r76.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6160:
        join (8|M0)                          L7792                                
L6176:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r113.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6296                  L6296                
L6208:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.3<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r77.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6296:
        join (8|M0)                          L7792                                
L6312:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6432                  L6432                
L6344:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.2<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6432:
        join (8|M0)                          L7792                                
L6448:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r113.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6568                  L6568                
L6480:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.1<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r79.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6568:
        join (8|M0)                          L7792                                
L6584:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6704                  L6704                
L6616:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.0<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r80.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6704:
        join (8|M0)                          L7792                                
L6720:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6840                  L6840                
L6752:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.7<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r89.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6840:
        join (8|M0)                          L7792                                
L6856:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r112.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6976                  L6976                
L6888:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.7<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r90.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6976:
        join (8|M0)                          L7792                                
L6992:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r112.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7112                  L7112                
L7024:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.6<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r91.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7112:
        join (8|M0)                          L7792                                
L7128:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r112.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7248                  L7248                
L7160:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.5<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r92.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7248:
        join (8|M0)                          L7792                                
L7264:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r112.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7384                  L7384                
L7296:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.4<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r93.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7384:
        join (8|M0)                          L7792                                
L7400:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r112.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7520                  L7520                
L7432:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.3<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r94.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7520:
        join (8|M0)                          L7792                                
L7536:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r112.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7656                  L7656                
L7568:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.2<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r95.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7656:
        join (8|M0)                          L7792                                
L7672:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r112.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7792                  L7792                
L7704:
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.1<0;0>:d     1152:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r96.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r3:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7792:
        join (8|M0)                          L7808                                
L7808:
(W)     mov (8|M0)               r127.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7832:
(W)     mov (16|M0)              null<1>:ud    0x880A4F10:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBA525E76:ud                             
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
