// float4 loads: each lane reads 16 bytes a step (count must be a multiple of 4, as the engine's cells*2048 always is). As ocloc compiled it from a throwaway .cl; not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@2}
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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shr (1|M0)               r3.0<1>:ud    r4.4<0;1,0>:ud    2:w               {A@1}
        mov (8|M0)               r5.0<1>:d     r1.0<1;1,0>:uw                  
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r3.0<0;1,0>:ud    r5.0<1;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L384                  L384                
L352:
        mov (8|M0)               r6.0<1>:d     0:w                              
        goto (8|M0)                          L384                  L712                
L384:
        join (8|M0)                          L712                                
L400:
        mov (8|M0)               r7.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r6.0<1>:d     0:w                              
L424:
(W)     mov (1|M0)               a0.0<1>:ud    r4.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,F@1}
        add (8|M0)               r18.0<1>:d    r7.0<1;1,0>:d     256:w               {Compacted}
(W)     mov (1|M0)               r3.4<1>:hf    0x1:hf                             
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22403500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   r3.0<0;1,0>:ud   {I@1}
        and (8|M0)               r14.0<1>:d    r10.0<1;1,0>:d    2139095040:d               {$2.dst}
        and (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     2139095040:d              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r14.0<1;1,0>:d    2139095040:d               {I@2}
        and (8|M0)               r15.0<1>:d    r11.0<1;1,0>:d    2139095040:d              
        and (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    2139095040:d              
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r13.0<1;1,0>:d    2139095040:d               {I@4}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r15.0<1;1,0>:d    2139095040:d               {I@3}
(~f0.1) cmp (8|M0)    (eq)f0.1   null<1>:d     r16.0<1;1,0>:d    2139095040:d               {I@3}
(f0.1)  sel (8|M0)               acc0.0<1>:d   r3.4<0;1,0>:w     0:w               {F@1}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     acc0.0<1;1,0>:d 
(~f1.1) goto (8|M0)                          L712                  L712                
L680:
        mov (8|M0)               r7.0<1>:d     r18.0<1;1,0>:d                  
(W)     jmpi                                 L424                                
L712:
        join (8|M0)                          L728                                
L728:
        shl (8|M0)               r19.0<1>:d    r5.0<1;1,0>:d     2:w               {Compacted}
        send.slm (8|M0)          null     r19     r6:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r20      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r21.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r21.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r20.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r21     null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
(~f1.0) goto (8|M0)                          L944                  L944                
L872:
        or (8|M0)                r22.0<1>:d    r19.0<1;1,0>:d    512:w               {Compacted}
        send.slm (8|M0)          r24      r19     null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r23      r22     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        or (8|M0)                r24.0<1>:d    r24.0<1;1,0>:d    r23.0<1;1,0>:d   {Compacted,$6.dst}
        send.slm (8|M0)          null     r19     r24:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L944:
        join (8|M0)                          L960                                
L960:
(W)     send.slm (1|M0)          r25      r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r26.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r26.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r25.0<1;1,0>:ud                  {$9.dst}
(W)     send.gtwy (1|M0)         null     r26     null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f0.1) goto (8|M0)                          L1152                  L1152                
L1080:
        or (8|M0)                r27.0<1>:d    r19.0<1;1,0>:d    256:w               {Compacted}
        send.slm (8|M0)          r29      r19     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r28      r27     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        or (8|M0)                r29.0<1>:d    r29.0<1;1,0>:d    r28.0<1;1,0>:d   {Compacted,$11.dst}
        send.slm (8|M0)          null     r19     r29:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
L1152:
        join (8|M0)                          L1168                                
L1168:
(W)     send.slm (1|M0)          r30      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r31.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r31.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r30.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r31     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f0.0) goto (8|M0)                          L1360                  L1360                
L1288:
        or (8|M0)                r32.0<1>:d    r19.0<1;1,0>:d    128:w               {Compacted}
        send.slm (8|M0)          r34      r19     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r33      r32     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        or (8|M0)                r34.0<1>:d    r34.0<1;1,0>:d    r33.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r19     r34:1   0x0            0x02000504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32.a32
L1360:
        join (8|M0)                          L1376                                
L1376:
(W)     send.slm (1|M0)          r35      r2      null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r36.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r36.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r35.0<1;1,0>:ud                  {$4.dst}
(W)     send.gtwy (1|M0)         null     r36     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f1.1) goto (8|M0)                          L1568                  L1568                
L1496:
        or (8|M0)                r37.0<1>:d    r19.0<1;1,0>:d    64:w               {Compacted}
        send.slm (8|M0)          r39      r19     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r37     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        or (8|M0)                r39.0<1>:d    r39.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted,$7.dst}
        send.slm (8|M0)          null     r19     r39:1   0x0            0x02000504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32.a32
L1568:
        join (8|M0)                          L1584                                
L1584:
(W)     send.slm (1|M0)          r40      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r41.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r41.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r40.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r41     null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f1.0) goto (8|M0)                          L1776                  L1776                
L1704:
        or (8|M0)                r42.0<1>:d    r19.0<1;1,0>:d    32:w               {Compacted}
        send.slm (8|M0)          r44      r19     null:0  0x0            0x02100500           {$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r43      r42     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$1.dst}
        or (8|M0)                r44.0<1>:d    r44.0<1;1,0>:d    r43.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r19     r44:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
L1776:
        join (8|M0)                          L1792                                
L1792:
(W)     send.slm (1|M0)          r45      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r46.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r46.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r45.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r46     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw             
(~f0.1) goto (8|M0)                          L1984                  L1984                
L1912:
        or (8|M0)                r47.0<1>:d    r19.0<1;1,0>:d    16:w               {Compacted}
        send.slm (8|M0)          r49      r19     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r48      r47     null:0  0x0            0x02100500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$0.dst}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r48.0<1;1,0>:d   {Compacted,$12.dst}
        send.slm (8|M0)          null     r19     r49:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
L1984:
        join (8|M0)                          L2000                                
L2000:
(W)     send.slm (1|M0)          r50      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r51.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r51.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r50.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r51     null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
(~f0.0) goto (8|M0)                          L2160                  L2160                
L2120:
        send.slm (8|M0)          r52      r19     null:0  0x0            0x02302500           {$0} // wr:1+0, rd:3; load.slm.d32x3.a32
        or (8|M0)                r55.0<1>:d    r52.0<1;1,0>:d    r54.0<1;1,0>:d   {Compacted,$0.dst}
        send.slm (8|M0)          null     r19     r55:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L2160:
        join (8|M0)                          L2176                                
L2176:
(W)     send.slm (1|M0)          r56      r2      null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r57.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r57.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r56.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r57     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f1.0) goto (8|M0)                          L2376                  L2376                
L2296:
(W)     mov (1|M0)               r4.0<1>:ud    0x4:uw                             
        send.slm (8|M0)          r59      r19     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r58      r4      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$5.dst}
        or (8|M0)                r59.0<1>:d    r59.0<1;1,0>:d    r58.0<0;1,0>:d   {Compacted,$3.dst}
        send.slm (8|M0)          null     r19     r59:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L2376:
        join (8|M0)                          L2392                                
L2392:
(W)     send.slm (1|M0)          r60      r2      null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r61.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r61.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r60.0<1;1,0>:ud                  {$10.dst}
(W)     send.gtwy (1|M0)         null     r61     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f1.0) goto (8|M0)                          L2592                  L2592                
L2496:
(W)     mov (1|M0)               r63.0<1>:ud   0x0:uw                             
(W)     mov (2|M0)               r65.0<1>:ud   r4.2<1;1,0>:ud                  
(W)     send.slm (1|M0)          r62      r63     null:0  0x0            0x02108500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (1|M0)    (eq)f1.1   r3.1<1>:d     r62.0<0;1,0>:d    0:w               {$15.dst}
(W)     mov (1|M0)               r64.0<1>:d    -r3.1<0;1,0>:d                   {I@1}
(W)     send.ugm (1|M0)          null     r65     r64:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2592:
        join (8|M0)                          L2608                                
L2608:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2632:
(W)     mov (16|M0)              null<1>:ud    0xF0608BB7:ud                             
(W)     mov (16|M0)              null<1>:ud    0x740DC571:ud                             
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
