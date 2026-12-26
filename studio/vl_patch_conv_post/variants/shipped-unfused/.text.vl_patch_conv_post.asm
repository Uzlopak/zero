L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r106.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r116.3<1>:d   r106.6<0;1,0>:d                  {A@1}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r116.4<1>:d   r116.3<0;1,0>:d   5:w               {I@2}
(W)     shl (1|M0)               r2.0<1>:d     r106.1<0;1,0>:d   7:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r106.8<0;1,0>:ub  3:w              
        mov (8|M0)               r109.0<1>:d   r4.0<1;1,0>:w                    {I@4}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r116.4<0;1,0>:ud  r2.4<0;1,0>:ud   {I@4}
        add3 (8|M0)              r108.0<1>:d   r2.0<0;0>:d       r2.1<0;0>:d       r109.0<1>:d      {I@2}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r108.0<1;1,0>:ud  0x480:uw              {I@1}
(~f0.0) goto (8|M0)                          L10392                  L10392                
L248:
(W)     add (1|M0)               r2.0<1>:d     r2.4<0;1,0>:d     -1:w               {Compacted}
(W)     add (1|M0)               r116.2<1>:d   r116.4<0;1,0>:d   24:w              
(W)     add (1|M0)               r116.1<1>:d   r116.4<0;1,0>:d   1:w              
(W)     add (1|M0)               r116.0<1>:d   r116.4<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r115.7<1>:d   r116.4<0;1,0>:d   3:w              
(W)     add (1|M0)               r115.6<1>:d   r116.4<0;1,0>:d   4:w              
(W)     add (1|M0)               r115.5<1>:d   r116.4<0;1,0>:d   5:w              
(W)     add (1|M0)               r115.4<1>:d   r116.4<0;1,0>:d   6:w              
(W)     add (1|M0)               r115.3<1>:d   r116.4<0;1,0>:d   7:w              
(W)     add (1|M0)               r115.2<1>:d   r116.4<0;1,0>:d   8:w              
(W)     add (1|M0)               r115.1<1>:d   r116.4<0;1,0>:d   9:w              
(W)     add (1|M0)               r115.0<1>:d   r116.4<0;1,0>:d   10:w               {Compacted}
(W)     add (1|M0)               r114.7<1>:d   r116.4<0;1,0>:d   11:w              
(W)     add (1|M0)               r114.6<1>:d   r116.4<0;1,0>:d   12:w              
(W)     add (1|M0)               r114.5<1>:d   r116.4<0;1,0>:d   13:w              
(W)     add (1|M0)               r114.4<1>:d   r116.4<0;1,0>:d   14:w              
(W)     add (1|M0)               r114.3<1>:d   r116.4<0;1,0>:d   15:w              
(W)     add (1|M0)               r114.2<1>:d   r116.4<0;1,0>:d   16:w              
(W)     add (1|M0)               r114.1<1>:d   r116.4<0;1,0>:d   17:w              
(W)     add (1|M0)               r114.0<1>:d   r116.4<0;1,0>:d   18:w               {Compacted}
(W)     add (1|M0)               r113.7<1>:d   r116.4<0;1,0>:d   19:w              
(W)     add (1|M0)               r113.6<1>:d   r116.4<0;1,0>:d   20:w              
(W)     add (1|M0)               r113.5<1>:d   r116.4<0;1,0>:d   21:w              
(W)     add (1|M0)               r113.4<1>:d   r116.4<0;1,0>:d   22:w              
(W)     add (1|M0)               r113.3<1>:d   r116.4<0;1,0>:d   23:w              
(W)     add (1|M0)               r113.2<1>:d   r116.4<0;1,0>:d   25:w              
(W)     add (1|M0)               r113.1<1>:d   r116.4<0;1,0>:d   26:w              
(W)     add (1|M0)               r113.0<1>:d   r116.4<0;1,0>:d   27:w               {Compacted}
(W)     add (1|M0)               r112.7<1>:d   r116.4<0;1,0>:d   28:w              
(W)     add (1|M0)               r112.6<1>:d   r116.4<0;1,0>:d   29:w              
(W)     add (1|M0)               r112.5<1>:d   r116.4<0;1,0>:d   30:w              
(W)     add (1|M0)               r112.4<1>:d   r116.4<0;1,0>:d   31:w              
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r99.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r100.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r101.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r102.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r103.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r104.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.3<1>:d     0:w                              
(W)     sel (1|M0)    (lt)f0.0   r112.2<1>:ud  r116.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r112.3<1>:ud  r116.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r112.1<1>:ud  r116.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r112.0<1>:ud  r116.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.7<1>:ud  r115.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.6<1>:ud  r115.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.5<1>:ud  r115.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.4<1>:ud  r115.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.3<1>:ud  r115.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.2<1>:ud  r115.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.1<1>:ud  r115.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r111.0<1>:ud  r115.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.7<1>:ud  r114.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.6<1>:ud  r114.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.5<1>:ud  r114.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.4<1>:ud  r114.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.3<1>:ud  r114.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.2<1>:ud  r114.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.1<1>:ud  r114.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r110.0<1>:ud  r114.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.7<1>:ud  r113.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.6<1>:ud  r113.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.5<1>:ud  r113.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.4<1>:ud  r113.4<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.3<1>:ud  r113.3<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.2<1>:ud  r113.2<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.1<1>:ud  r113.1<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r107.0<1>:ud  r113.0<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.7<1>:ud    r112.7<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.6<1>:ud    r112.6<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.5<1>:ud    r112.5<0;1,0>:ud  r2.0<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r3.4<1>:ud    r112.4<0;1,0>:ud  r2.0<0;1,0>:ud  
L1760:
(W)     shl (1|M0)               r2.1<1>:d     r3.3<0;1,0>:d     5:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
        mad (8|M0)               r4.0<1>:d     r2.1<0;0>:d       r108.0<1;0>:d     1536:w               {I@2}
(W)     shl (1|M0)               r2.0<1>:d     r3.3<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r3.3<0;1,0>:ud    0x2F:uw             
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22804500           {ExBSO,A@3,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r109.0<1;1,0>:d  {I@3}
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r112.2<0;0>:d     384:w              
        send.ugm (8|M0)          r13      r4      null:0  a0.0        0x22804500           {ExBSO,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r112.1<0;0>:d     384:w              
        mad (8|M0)               r32.0<1>:d    acc0.0<1;0>:d     r112.0<0;0>:d     384:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r31.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r23      r22     null:0  a0.0        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r24      r31     null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r25      r32     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r111.7<0;0>:d     384:w              
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r111.6<0;0>:d     384:w               {$5.src}
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r111.5<0;0>:d     384:w               {$6.src}
        mad (8|M0)               r31.0<1>:d    acc0.0<1;0>:d     r111.4<0;0>:d     384:w               {$7.src}
        mad (8|M0)               r32.0<1>:d    acc0.0<1;0>:d     r111.3<0;0>:d     384:w               {$8.src}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@5}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r26      r33     null:0  a0.0        0x22100500           {ExBSO,A@5,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r4      null:0  a0.0        0x22100500           {ExBSO,A@4,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r22     null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r29      r31     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r32     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r111.1<0;0>:d     384:w              
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r111.0<0;0>:d     384:w               {$11.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$10.src}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r35      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r22     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r111.2<0;0>:d     384:w              
        mad (8|M0)               r31.0<1>:d    acc0.0<1;0>:d     r110.7<0;0>:d     384:w               {$12.src}
        mad (8|M0)               r4.0<1>:d     acc0.0<1;0>:d     r110.4<0;0>:d     384:w               {$14.src}
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r110.3<0;0>:d     384:w               {$15.src}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   2:w               {$9.src}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@4}
        send.ugm (8|M0)          r34      r33     null:0  a0.0        0x22100500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r37      r31     null:0  a0.0        0x22100500           {ExBSO,A@3,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r40      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r41      r22     null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.7<0;0>:d     384:w              
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r107.6<0;0>:d     384:w               {$5.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$4.src}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
        dpas.8x8 (8|M0)          r42:f         r42:f             r5:hf             r23.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r50:f         r50:f             r13:hf            r23.0:hf         {$3}
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r110.6<0;0>:d     384:w              
        mad (8|M0)               r24.0<1>:d    acc0.0<1;0>:d     r110.5<0;0>:d     384:w               {$3.src}
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r38      r23     null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r24     null:0  a0.0        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r110.2<0;0>:d     384:w              
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r110.1<0;0>:d     384:w               {$6.src}
        shl (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mad (8|M0)               r24.0<1>:d    acc0.0<1;0>:d     r110.0<0;0>:d     384:w               {$7.src}
        send.ugm (8|M0)          r26      r25     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.5<0;0>:d     384:w              
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r25.0<1>:d    acc2.0<1;1,0>:d   2:w               {$8.src}
        send.ugm (8|M0)          r29      r4      null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r30      r22     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r27      r23     null:0  a0.0        0x22100500           {ExBSO,A@3,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r28      r24     null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r31      r25     null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r112.3<0;0>:d     384:w              
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r107.2<0;0>:d     384:w               {$10.src}
        mad (8|M0)               r23.0<1>:d    acc0.0<1;0>:d     r107.4<0;0>:d     384:w               {$11.src}
        mad (8|M0)               r24.0<1>:d    acc0.0<1;0>:d     r107.3<0;0>:d     384:w               {$12.src}
        mad (8|M0)               r25.0<1>:d    acc0.0<1;0>:d     r107.1<0;0>:d     384:w               {$13.src}
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$9.src}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@5}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r32      r23     null:0  a0.0        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r33      r24     null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r107.0<0;0>:d     384:w              
        mad (8|M0)               r24.0<1>:d    acc0.0<1;0>:d     r3.7<0;0>:d       384:w               {$15.src}
        shl (8|M0)               r23.0<1>:d    acc2.0<1;1,0>:d   2:w               {$14.src}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.allwr                           ($0,$1,$2,$6,$7,$14,$15)                
        dpas.8x8 (8|M0)          r58:f         r58:f             r5:hf             r34.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r66:f         r66:f             r13:hf            r34.0:hf         {$2}
        sync.nop                             null                             {Compacted,$2.src}
        send.ugm (8|M0)          r34      r4      null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r35      r22     null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r36      r25     null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mad (8|M0)               acc2.0<1>:d   acc0.0<1;0>:d     r3.6<0;0>:d       384:w              
        mad (8|M0)               r22.0<1>:d    acc0.0<1;0>:d     r3.5<0;0>:d       384:w               {$4.src}
        mad (8|M0)               acc0.0<1>:d   acc0.0<1;0>:d     r3.4<0;0>:d       384:w              
        shl (8|M0)               r4.0<1>:d     acc2.0<1;1,0>:d   2:w               {$0.src}
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r25.0<1>:d    acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r37      r23     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r38      r24     null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r39      r4      null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r40      r22     null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r41      r25     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13)                
        dpas.8x8 (8|M0)          r74:f         r74:f             r5:hf             r26.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r82:f         r82:f             r13:hf            r26.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r90:f         r90:f             r5:hf             r34.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r98:f         r98:f             r13:hf            r34.0:hf         {$1}
(~f1.1) goto (8|M0)                          L3528                  L3528                
L3504:
(W)     add (1|M0)               r3.3<1>:d     r3.3<0;1,0>:d     1:w               {Compacted}
(W)     jmpi                                 L1760                                
L3528:
        join (8|M0)                          L10392                                
L3544:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        shl (8|M0)               r110.0<1>:d   r108.0<1;1,0>:d   2:w               {Compacted}
(W)     mul (1|M0)               r2.0<1>:d     r116.3<0;1,0>:d   0x9000:uw             
        add (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$1.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        or (8|M0)                acc2.0<1>:d   r2.0<0;1,0>:d     r108.0<1;1,0>:d  {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r116.1<0;1,0>:ud  r2.4<0;1,0>:ud  
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$11.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L3912                  L3912                
L3760:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r116.1<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r43.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$14.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L3912:
        join (8|M0)                          L10392                                
L3928:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r116.0<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4120                  L4120                
L3960:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r116.0<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r44.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$3.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4120:
        join (8|M0)                          L10392                                
L4136:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r115.7<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4336                  L4336                
L4168:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.7<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r45.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($4,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$6.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4336:
        join (8|M0)                          L10392                                
L4352:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.6<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L4552                  L4552                
L4384:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.6<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r46.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($4,$7,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$9.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4552:
        join (8|M0)                          L10392                                
L4568:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.5<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L4768                  L4768                
L4600:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.5<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r47.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($4,$7,$10,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4768:
        join (8|M0)                          L10392                                
L4784:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r115.4<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4984                  L4984                
L4816:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.4<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r48.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($4,$7,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$3.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4984:
        join (8|M0)                          L10392                                
L5000:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r115.3<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L5200                  L5200                
L5032:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.3<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r49.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted}
        sync.allrd                           ($4,$5,$7,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$8.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5200:
        join (8|M0)                          L10392                                
L5216:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r115.2<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5416                  L5416                
L5248:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.2<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r58.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($4,$5,$7,$9,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5416:
        join (8|M0)                          L10392                                
L5432:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r115.1<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L5632                  L5632                
L5464:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.1<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r59.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$4,$5,$7,$9,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$6.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5632:
        join (8|M0)                          L10392                                
L5648:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r115.0<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L5848                  L5848                
L5680:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r115.0<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$4,$5,$7,$8,$9,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5848:
        join (8|M0)                          L10392                                
L5864:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.7<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6064                  L6064                
L5896:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.7<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r61.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$3,$4,$5,$7,$8,$9,$10,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$11.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6064:
        join (8|M0)                          L10392                                
L6080:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.6<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L6280                  L6280                
L6112:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.6<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r62.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$3,$4,$5,$7,$8,$9,$10,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$11.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6280:
        join (8|M0)                          L10392                                
L6296:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r114.5<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L6496                  L6496                
L6328:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.5<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r63.0<1;1,0>:f    r71.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6496:
        join (8|M0)                          L10392                                
L6512:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.4<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L6712                  L6712                
L6544:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.4<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r64.0<1;1,0>:f    r72.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$1.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$12.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6712:
        join (8|M0)                          L10392                                
L6728:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r114.3<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L6928                  L6928                
L6760:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.3<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r65.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$7.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6928:
        join (8|M0)                          L10392                                
L6944:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r114.2<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L7152                  L7152                
L6976:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r2.0<1>:d     r114.2<0;1,0>:d   1152:w               {Compacted}
        add (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r82.0<1;1,0>:f   {Compacted,$1.dst}
        or (8|M0)                acc2.0<1>:d   r2.0<0;1,0>:d     r108.0<1;1,0>:d  {I@1}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc2.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$14.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$5.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7152:
        join (8|M0)                          L10392                                
L7168:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r114.1<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L7368                  L7368                
L7200:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.1<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$0.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$8.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7368:
        join (8|M0)                          L10392                                
L7384:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.0<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L7584                  L7584                
L7416:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r114.0<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r76.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$13.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$6.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7584:
        join (8|M0)                          L10392                                
L7600:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.7<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L7800                  L7800                
L7632:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.7<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r77.0<1;1,0>:f    r85.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$11.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$1.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7800:
        join (8|M0)                          L10392                                
L7816:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r113.6<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8016                  L8016                
L7848:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.6<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r78.0<1;1,0>:f    r86.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$15.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$4.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8016:
        join (8|M0)                          L10392                                
L8032:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.5<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L8232                  L8232                
L8064:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.5<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r79.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$14.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8232:
        join (8|M0)                          L10392                                
L8248:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r113.4<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L8448                  L8448                
L8280:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.4<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r80.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$0.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8448:
        join (8|M0)                          L10392                                
L8464:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.3<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L8664                  L8664                
L8496:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.3<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r81.0<1;1,0>:f    r89.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$13.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8664:
        join (8|M0)                          L10392                                
L8680:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r116.2<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L8880                  L8880                
L8712:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r116.2<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r90.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$2.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$11.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8880:
        join (8|M0)                          L10392                                
L8896:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.2<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9096                  L9096                
L8928:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.2<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r91.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$12.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$15.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9096:
        join (8|M0)                          L10392                                
L9112:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r113.1<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L9312                  L9312                
L9144:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.1<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r92.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$10.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9312:
        join (8|M0)                          L10392                                
L9328:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r113.0<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L9528                  L9528                
L9360:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r113.0<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r93.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$5.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$9.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9528:
        join (8|M0)                          L10392                                
L9544:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r112.7<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L9744                  L9744                
L9576:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.7<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r94.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$3.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9744:
        join (8|M0)                          L10392                                
L9760:
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r112.6<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f1.0) goto (8|M0)                          L9960                  L9960                
L9792:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.6<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r95.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$2.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9960:
        join (8|M0)                          L10392                                
L9976:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r112.5<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L10176                  L10176                
L10008:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.5<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r96.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$1.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$12.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10176:
        join (8|M0)                          L10392                                
L10192:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r112.4<0;1,0>:ud  r2.4<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L10392                  L10392                
L10224:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r108.0<1;0>:d     r112.4<0;0>:d     1152:w              
        add (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted,$1.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          r5       r110    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r7       r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r5.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,$5.dst}
        send.ugm (8|M0)          null     r6      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10392:
        join (8|M0)                          L10408                                
L10408:
(W)     mov (8|M0)               r127.0<1>:f   r106.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L10432:
(W)     mov (16|M0)              null<1>:ud    0x58F06863:ud                             
(W)     mov (16|M0)              null<1>:ud    0x32F00BBE:ud                             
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
