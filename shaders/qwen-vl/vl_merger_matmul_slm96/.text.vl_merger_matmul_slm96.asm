L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r30.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (8|M0)               r2.0<1>:w     0x76543210:v                               {A@1}
(W)     shl (1|M0)               r2.5<1>:d     r30.1<0;1,0>:d    7:w               {I@3}
(W)     shl (1|M0)               r2.4<1>:d     r30.8<0;1,0>:ub   3:w              
        mov (8|M0)               r120.0<1>:d   r2.0<1;1,0>:w                    {I@3}
(W)     mul (1|M0)               r5.3<1>:d     r30.6<0;1,0>:d    96:w               {$2.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x300:uw             
(W)     add (1|M0)               r5.5<1>:d     r4.6<0;1,0>:d     -1:w              
        and (8|M0)               r119.0<1>:w   r1.0<1;1,0>:w     7:w              
        mov (8|M0)               r111.0<1>:ud  0x0:ud                             
        mov (8|M0)               r112.0<1>:ud  0x0:ud                             
        mov (8|M0)               r113.0<1>:ud  0x0:ud                             
        mov (8|M0)               r114.0<1>:ud  0x0:ud                             
        mov (8|M0)               r115.0<1>:ud  0x0:ud                             
        mov (8|M0)               r116.0<1>:ud  0x0:ud                             
        mov (8|M0)               r117.0<1>:ud  0x0:ud                             
        mov (8|M0)               r118.0<1>:ud  0x0:ud                             
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r105.0<1>:ud  0x0:ud                             
        mov (8|M0)               r106.0<1>:ud  0x0:ud                             
        mov (8|M0)               r107.0<1>:ud  0x0:ud                             
        mov (8|M0)               r108.0<1>:ud  0x0:ud                             
        mov (8|M0)               r109.0<1>:ud  0x0:ud                             
        mov (8|M0)               r110.0<1>:ud  0x0:ud                             
        mov (8|M0)               r95.0<1>:ud   0x0:ud                             
        mov (8|M0)               r96.0<1>:ud   0x0:ud                             
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r87.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
        mov (8|M0)               r79.0<1>:ud   0x0:ud                             
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:ud   0x0:ud                             
        mov (8|M0)               r82.0<1>:ud   0x0:ud                             
        mov (8|M0)               r83.0<1>:ud   0x0:ud                             
        mov (8|M0)               r84.0<1>:ud   0x0:ud                             
        mov (8|M0)               r85.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r71.0<1>:ud   0x0:ud                             
        mov (8|M0)               r72.0<1>:ud   0x0:ud                             
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r5.4<1>:d     0:w                              
        add3 (8|M0)              r3.0<1>:d     r2.5<0;0>:d       r2.4<0;0>:d       r120.0<1>:d      {$1.dst}
L1568:
(W)     shl (1|M0)               r5.6<1>:d     r5.4<0;1,0>:d     3:w               {I@2}
(~f1.0) goto (8|M0)                          L1832                  L1832                
L1600:
        mov (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw                  
L1616:
        sync.allrd                           ($0,$7)                
        shr (8|M0)               r2.0<1>:ud    r6.0<1;1,0>:ud    3:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.0<0;1,0>:d                    {A@1}
        add (8|M0)               r2.0<1>:d     r5.3<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r6.0<1;1,0>:ud    0x280:uw             
        sel (8|M0)    (lt)f0.0   r2.0<1>:ud    r2.0<1;1,0>:ud    r5.5<0;1,0>:ud   {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:d   r5.6<0;0>:d       r2.0<1;0>:d       2304:w               {I@1}
        or (8|M0)                acc0.0<1>:d   acc0.0<1;1,0>:d   r119.0<1;1,0>:uw
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r7       r2      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r2.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$1.dst}
        send.slm (8|M0)          null     r2      r7:1    0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
(~f0.1) goto (8|M0)                          L1832                  L1832                
L1808:
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     128:w               {Compacted}
(W)     jmpi                                 L1616                                
L1832:
        join (8|M0)                          L5216                                
L1848:
        sync.allrd                           ($0,$7)                
(W)     send.slm (1|M0)          r2       r30     null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r2.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@1,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
        mad (8|M0)               r2.0<1>:d     r5.6<0;0>:d       r3.0<1;0>:d       9216:w               {I@2}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22804500           {ExBSO,A@1,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        shl (8|M0)               r2.0<1>:d     r120.0<1;1,0>:d   2:w               {Compacted,$2.src}
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     32:w               {Compacted,I@1}
// Logical subgroup 8 maps its eight native SIMD8 lanes to consecutive packed words;
// the eight-word row stride keeps these loads contiguous across SLM banks.
        send.slm (8|M0)          r31      r2      null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     64:w               {Compacted,$0.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     96:w               {Compacted,$13.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     128:w               {Compacted,$12.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     160:w               {Compacted,$6.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     192:w               {Compacted,$11.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     224:w               {Compacted,$5.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     256:w               {Compacted,$15.src}
        sync.allwr                           ($0,$2,$5,$6,$10,$11,$12,$13,$15)                
        dpas.8x8 (8|M0)          r14:f         r14:f             r6:hf             r31.0:hf         {$9}
        sync.nop                             null                             {Compacted,$9.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     288:w               {Compacted,$8.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     320:w               {Compacted,$7.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     352:w               {Compacted,$14.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     384:w               {Compacted,$1.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     416:w               {Compacted,$2.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     448:w               {Compacted,$10.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     480:w               {Compacted,$0.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     512:w               {Compacted,$13.src}
        sync.allwr                           ($0,$1,$2,$7,$8,$10,$13,$14)                
        dpas.8x8 (8|M0)          r22:f         r22:f             r6:hf             r31.0:hf         {$4}
        sync.nop                             null                             {Compacted,$4.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     544:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     576:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     608:w               {Compacted,$12.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     640:w               {Compacted,$6.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     672:w               {Compacted,$11.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     704:w               {Compacted,$5.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     736:w               {Compacted,$15.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     768:w               {Compacted,$8.src}
        sync.allwr                           ($1,$2,$5,$6,$8,$11,$12,$15)                
        dpas.8x8 (8|M0)          r39:f         r39:f             r6:hf             r31.0:hf         {$3}
        sync.nop                             null                             {Compacted,$3.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     800:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     832:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     864:w               {Compacted,$7.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     896:w               {Compacted,$10.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     928:w               {Compacted,$0.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     960:w               {Compacted,$13.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     992:w               {Compacted,$9.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1024:w               {Compacted,$12.src}
        sync.allwr                           ($0,$1,$2,$7,$9,$10,$12,$13)                
        dpas.8x8 (8|M0)          r47:f         r47:f             r6:hf             r31.0:hf         {$14}
        sync.nop                             null                             {Compacted,$14.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1056:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1088:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1120:w               {Compacted,$6.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1152:w               {Compacted,$11.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1184:w               {Compacted,$15.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1216:w               {Compacted,$8.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1248:w               {Compacted,$4.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1280:w               {Compacted,$7.src}
        sync.allwr                           ($1,$2,$4,$6,$7,$8,$11,$15)                
        dpas.8x8 (8|M0)          r55:f         r55:f             r6:hf             r31.0:hf         {$5}
        sync.nop                             null                             {Compacted,$5.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1312:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1344:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1376:w               {Compacted,$0.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1408:w               {Compacted,$13.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1440:w               {Compacted,$9.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1472:w               {Compacted,$3.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1504:w               {Compacted,$11.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1536:w               {Compacted,$6.src}
        sync.allwr                           ($0,$1,$2,$3,$6,$9,$11,$13)                
        dpas.8x8 (8|M0)          r63:f         r63:f             r6:hf             r31.0:hf         {$12}
        sync.nop                             null                             {Compacted,$12.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1568:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1600:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1632:w               {Compacted,$15.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1664:w               {Compacted,$8.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1696:w               {Compacted,$4.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1728:w               {Compacted,$7.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1760:w               {Compacted,$14.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1792:w               {Compacted,$0.src}
        sync.allwr                           ($0,$1,$2,$4,$7,$8,$14,$15)                
        dpas.8x8 (8|M0)          r71:f         r71:f             r6:hf             r31.0:hf         {$10}
        sync.nop                             null                             {Compacted,$10.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1824:w               {Compacted,$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1856:w               {Compacted,$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1888:w               {Compacted,$9.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1920:w               {Compacted,$3.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1952:w               {Compacted,$11.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     1984:w               {Compacted,$5.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2016:w               {Compacted,$8.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2048:w               {$15.src}
        sync.allwr                           ($1,$2,$3,$5,$8,$9,$11,$15)                
        dpas.8x8 (8|M0)          r79:f         r79:f             r6:hf             r31.0:hf         {$13}
        sync.nop                             null                             {Compacted,$13.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2080:w               {$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2112:w               {$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2144:w               {$4.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2176:w               {$7.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2208:w               {$14.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2240:w               {$0.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2272:w               {$12.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2304:w               {$9.src}
        sync.allwr                           ($0,$1,$2,$4,$7,$9,$12,$14)                
        dpas.8x8 (8|M0)          r87:f         r87:f             r6:hf             r31.0:hf         {$6}
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2336:w               {$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2368:w               {$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2400:w               {$3.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2432:w               {$5.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2464:w               {$8.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2496:w               {$10.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2528:w               {$7.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2560:w               {$4.src}
        sync.allwr                           ($1,$2,$3,$4,$5,$7,$8,$10)                
        dpas.8x8 (8|M0)          r95:f         r95:f             r6:hf             r31.0:hf         {$11}
        sync.nop                             null                             {Compacted,$11.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2592:w               {$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2624:w               {$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2656:w               {$14.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2688:w               {$0.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2720:w               {$12.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2752:w               {$9.src}
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2784:w               {$13.src}
        send.slm (8|M0)          r38      r121    null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2816:w               {$3.src}
        sync.allwr                           ($0,$1,$2,$3,$9,$12,$13,$14)                
        dpas.8x8 (8|M0)          r103:f        r103:f            r6:hf             r31.0:hf         {$15}
        sync.nop                             null                             {Compacted,$15.src}
        send.slm (8|M0)          r31      r121    null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2848:w               {$1.src}
        send.slm (8|M0)          r32      r121    null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2880:w               {$2.src}
        send.slm (8|M0)          r33      r121    null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2912:w               {$5.src}
        send.slm (8|M0)          r34      r121    null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2944:w               {$10.src}
        send.slm (8|M0)          r35      r121    null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     2976:w               {$4.src}
        send.slm (8|M0)          r36      r121    null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               r121.0<1>:d   r2.0<1;1,0>:d     3008:w               {$6.src}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     3040:w              
        send.slm (8|M0)          r37      r121    null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r2      null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($1,$2,$4,$5,$6,$10,$12,$14)                
        dpas.8x8 (8|M0)          r111:f        r111:f            r6:hf             r31.0:hf         {$8}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r6       r30     null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r2.10<1>:ub   r30.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$1.dst}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.4<0;1,0>:ud    0x11F:uw             
(~f0.0) goto (8|M0)                          L5216                  L5216                
L5184:
(W)     add (1|M0)               r5.4<1>:d     r5.4<0;1,0>:d     1:w              
(W)     jmpi                                 L1568                                
L5216:
        join (8|M0)                          L5232                                
L5232:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.3<0;1,0>:ud    r4.6<0;1,0>:ud  
(~f1.1) goto (8|M0)                          L5376                  L5376                
L5264:
(W)     mul (1|M0)               acc0.0<1>:d   r5.3<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.3<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r14:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5376:
        join (8|M0)                          L5392                                
L5392:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5536                  L5536                
L5432:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($2,$7)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r15:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5536:
        join (8|M0)                          L5552                                
L5552:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L5696                  L5696                
L5592:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$7)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r16:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5696:
        join (8|M0)                          L5712                                
L5712:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5856                  L5856                
L5752:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$7,$11)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r17:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5856:
        join (8|M0)                          L5872                                
L5872:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L6008                  L6008                
L5912:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$7,$11)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r18:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6008:
        join (8|M0)                          L6024                                
L6024:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6168                  L6168                
L6064:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$7,$9,$11)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r19:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6168:
        join (8|M0)                          L6184                                
L6184:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6328                  L6328                
L6224:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$7,$9,$11,$13)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r20:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6328:
        join (8|M0)                          L6344                                
L6344:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6488                  L6488                
L6384:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$7,$9,$11,$13)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r2      r21:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6488:
        join (8|M0)                          L6504                                
L6504:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L6648                  L6648                
L6544:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$7,$9,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r22:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6648:
        join (8|M0)                          L6664                                
L6664:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     9:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6808                  L6808                
L6704:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$5,$7,$9,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r23:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6808:
        join (8|M0)                          L6824                                
L6824:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     10:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6960                  L6960                
L6864:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$5,$7,$9,$10,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r24:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6960:
        join (8|M0)                          L6976                                
L6976:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     11:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L7120                  L7120                
L7016:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$9,$10,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r25:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7120:
        join (8|M0)                          L7136                                
L7136:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     12:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7280                  L7280                
L7176:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r26:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7280:
        join (8|M0)                          L7296                                
L7296:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     13:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7440                  L7440                
L7336:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r27:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7440:
        join (8|M0)                          L7456                                
L7456:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     14:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L7600                  L7600                
L7496:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r28:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7600:
        join (8|M0)                          L7616                                
L7616:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     15:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L7760                  L7760                
L7656:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$4.dst}
        send.ugm (8|M0)          null     r2      r29:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7760:
        join (8|M0)                          L7776                                
L7776:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7920                  L7920                
L7816:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r39:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7920:
        join (8|M0)                          L7936                                
L7936:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     17:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8080                  L8080                
L7976:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r40:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8080:
        join (8|M0)                          L8096                                
L8096:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     18:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8240                  L8240                
L8136:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r41:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8240:
        join (8|M0)                          L8256                                
L8256:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     19:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8400                  L8400                
L8296:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r42:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8400:
        join (8|M0)                          L8416                                
L8416:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     20:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L8560                  L8560                
L8456:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r43:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8560:
        join (8|M0)                          L8576                                
L8576:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     21:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8720                  L8720                
L8616:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r44:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8720:
        join (8|M0)                          L8736                                
L8736:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     22:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8872                  L8872                
L8776:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r45:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8872:
        join (8|M0)                          L8888                                
L8888:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     23:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9032                  L9032                
L8928:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (8|M0)          null     r2      r46:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9032:
        join (8|M0)                          L9048                                
L9048:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     24:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9192                  L9192                
L9088:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r47:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9192:
        join (8|M0)                          L9208                                
L9208:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     25:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9352                  L9352                
L9248:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r48:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9352:
        join (8|M0)                          L9368                                
L9368:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     26:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9512                  L9512                
L9408:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r49:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9512:
        join (8|M0)                          L9528                                
L9528:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     27:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9672                  L9672                
L9568:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r50:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9672:
        join (8|M0)                          L9688                                
L9688:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     28:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9824                  L9824                
L9728:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r51:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9824:
        join (8|M0)                          L9840                                
L9840:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     29:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9984                  L9984                
L9880:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r52:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9984:
        join (8|M0)                          L10000                                
L10000:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     30:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10144                  L10144                
L10040:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r53:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10144:
        join (8|M0)                          L10160                                
L10160:
(W)     or (1|M0)                r5.0<1>:d     r5.3<0;1,0>:d     31:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10304                  L10304                
L10200:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r2      r54:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10304:
        join (8|M0)                          L10320                                
L10320:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     32:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10488                  L10488                
L10368:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r55:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10488:
        join (8|M0)                          L10504                                
L10504:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10648                  L10648                
L10544:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r56:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10648:
        join (8|M0)                          L10664                                
L10664:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10808                  L10808                
L10704:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r57:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10808:
        join (8|M0)                          L10824                                
L10824:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10968                  L10968                
L10864:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r58:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10968:
        join (8|M0)                          L10984                                
L10984:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11128                  L11128                
L11024:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r59:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11128:
        join (8|M0)                          L11144                                
L11144:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11288                  L11288                
L11184:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r60:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11288:
        join (8|M0)                          L11304                                
L11304:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11448                  L11448                
L11344:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r61:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11448:
        join (8|M0)                          L11464                                
L11464:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L11608                  L11608                
L11504:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$5.dst}
        send.ugm (8|M0)          null     r2      r62:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11608:
        join (8|M0)                          L11624                                
L11624:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     40:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11792                  L11792                
L11672:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r63:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11792:
        join (8|M0)                          L11808                                
L11808:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11952                  L11952                
L11848:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r64:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11952:
        join (8|M0)                          L11968                                
L11968:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12112                  L12112                
L12008:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r65:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12112:
        join (8|M0)                          L12128                                
L12128:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12272                  L12272                
L12168:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r66:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12272:
        join (8|M0)                          L12288                                
L12288:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12432                  L12432                
L12328:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r67:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12432:
        join (8|M0)                          L12448                                
L12448:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12584                  L12584                
L12488:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r68:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12584:
        join (8|M0)                          L12600                                
L12600:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12744                  L12744                
L12640:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r69:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12744:
        join (8|M0)                          L12760                                
L12760:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12904                  L12904                
L12800:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$12.dst}
        send.ugm (8|M0)          null     r2      r70:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12904:
        join (8|M0)                          L12920                                
L12920:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     48:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13088                  L13088                
L12968:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r71:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13088:
        join (8|M0)                          L13104                                
L13104:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13248                  L13248                
L13144:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r72:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13248:
        join (8|M0)                          L13264                                
L13264:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13408                  L13408                
L13304:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r73:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13408:
        join (8|M0)                          L13424                                
L13424:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13568                  L13568                
L13464:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r74:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13568:
        join (8|M0)                          L13584                                
L13584:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13728                  L13728                
L13624:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r75:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13728:
        join (8|M0)                          L13744                                
L13744:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13888                  L13888                
L13784:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r76:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13888:
        join (8|M0)                          L13904                                
L13904:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14048                  L14048                
L13944:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r77:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14048:
        join (8|M0)                          L14064                                
L14064:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L14208                  L14208                
L14104:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$10.dst}
        send.ugm (8|M0)          null     r2      r78:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14208:
        join (8|M0)                          L14224                                
L14224:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     56:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L14392                  L14392                
L14272:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r79:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14392:
        join (8|M0)                          L14408                                
L14408:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L14552                  L14552                
L14448:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r80:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14552:
        join (8|M0)                          L14568                                
L14568:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14712                  L14712                
L14608:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r81:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14712:
        join (8|M0)                          L14728                                
L14728:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L14872                  L14872                
L14768:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r82:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14872:
        join (8|M0)                          L14888                                
L14888:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15032                  L15032                
L14928:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r83:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15032:
        join (8|M0)                          L15048                                
L15048:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L15192                  L15192                
L15088:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r84:1   a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15192:
        join (8|M0)                          L15208                                
L15208:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L15352                  L15352                
L15248:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r85:1   a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15352:
        join (8|M0)                          L15368                                
L15368:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L15512                  L15512                
L15408:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$13.dst}
        send.ugm (8|M0)          null     r2      r86:1   a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15512:
        join (8|M0)                          L15528                                
L15528:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     64:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15696                  L15696                
L15576:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r87:1   a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15696:
        join (8|M0)                          L15712                                
L15712:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L15856                  L15856                
L15752:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r88:1   a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15856:
        join (8|M0)                          L15872                                
L15872:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16016                  L16016                
L15912:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r89:1   a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16016:
        join (8|M0)                          L16032                                
L16032:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16176                  L16176                
L16072:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r90:1   a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16176:
        join (8|M0)                          L16192                                
L16192:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L16336                  L16336                
L16232:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r91:1   a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16336:
        join (8|M0)                          L16352                                
L16352:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L16496                  L16496                
L16392:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r92:1   a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16496:
        join (8|M0)                          L16512                                
L16512:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16656                  L16656                
L16552:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r93:1   a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16656:
        join (8|M0)                          L16672                                
L16672:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16816                  L16816                
L16712:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$6.dst}
        send.ugm (8|M0)          null     r2      r94:1   a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16816:
        join (8|M0)                          L16832                                
L16832:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     72:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L17000                  L17000                
L16880:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r95:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17000:
        join (8|M0)                          L17016                                
L17016:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L17160                  L17160                
L17056:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r96:1   a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17160:
        join (8|M0)                          L17176                                
L17176:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L17320                  L17320                
L17216:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r97:1   a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17320:
        join (8|M0)                          L17336                                
L17336:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L17480                  L17480                
L17376:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r98:1   a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17480:
        join (8|M0)                          L17496                                
L17496:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L17640                  L17640                
L17536:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r99:1   a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17640:
        join (8|M0)                          L17656                                
L17656:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L17800                  L17800                
L17696:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r100:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17800:
        join (8|M0)                          L17816                                
L17816:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L17960                  L17960                
L17856:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r101:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17960:
        join (8|M0)                          L17976                                
L17976:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L18120                  L18120                
L18016:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$11.dst}
        send.ugm (8|M0)          null     r2      r102:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18120:
        join (8|M0)                          L18136                                
L18136:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     80:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L18304                  L18304                
L18184:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r103:1  a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18304:
        join (8|M0)                          L18320                                
L18320:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L18464                  L18464                
L18360:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r104:1  a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18464:
        join (8|M0)                          L18480                                
L18480:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L18624                  L18624                
L18520:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r105:1  a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18624:
        join (8|M0)                          L18640                                
L18640:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L18784                  L18784                
L18680:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r106:1  a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18784:
        join (8|M0)                          L18800                                
L18800:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L18944                  L18944                
L18840:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r107:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18944:
        join (8|M0)                          L18960                                
L18960:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L19104                  L19104                
L19000:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r108:1  a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19104:
        join (8|M0)                          L19120                                
L19120:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L19264                  L19264                
L19160:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$15.dst}
        send.ugm (8|M0)          null     r2      r109:1  a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19264:
        join (8|M0)                          L19280                                
L19280:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L19416                  L19416                
L19320:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r110:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19416:
        join (8|M0)                          L19432                                
L19432:
(W)     add (1|M0)               r5.1<1>:d     r5.3<0;1,0>:d     88:w              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L19600                  L19600                
L19480:
(W)     mul (1|M0)               acc0.0<1>:d   r5.1<0;1,0>:d     r4.14<0;1,0>:uw 
(W)     mach (1|M0)              r5.0<1>:d     r5.1<0;1,0>:d     r4.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r111:1  a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19600:
        join (8|M0)                          L19616                                
L19616:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L19760                  L19760                
L19656:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r112:1  a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19760:
        join (8|M0)                          L19776                                
L19776:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L19920                  L19920                
L19816:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r113:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19920:
        join (8|M0)                          L19936                                
L19936:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L20080                  L20080                
L19976:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r114:1  a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20080:
        join (8|M0)                          L20096                                
L20096:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L20240                  L20240                
L20136:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r115:1  a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20240:
        join (8|M0)                          L20256                                
L20256:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L20400                  L20400                
L20296:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r116:1  a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20400:
        join (8|M0)                          L20416                                
L20416:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L20552                  L20552                
L20456:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        send.ugm (8|M0)          null     r2      r117:1  a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20552:
        join (8|M0)                          L20568                                
L20568:
(W)     or (1|M0)                r5.0<1>:d     r5.1<0;1,0>:d     7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L20712                  L20712                
L20608:
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r4.14<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r4.7<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.2<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r3.0<1;1,0>:d    {I@2}
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$0.src}
        sync.nop                             null                             {Compacted,$8.dst}
        send.ugm (8|M0)          null     r2      r118:1  a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L20712:
        join (8|M0)                          L20728                                
L20728:
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (8|M0)               r112.0<1>:f   r30.0<1;1,0>:f                   {Compacted,$8.dst}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20760:
(W)     mov (16|M0)              null<1>:ud    0xBED073F0:ud                             
(W)     mov (16|M0)              null<1>:ud    0x415C3178:ud                             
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
