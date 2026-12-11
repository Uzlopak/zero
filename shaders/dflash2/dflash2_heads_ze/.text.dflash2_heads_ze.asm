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
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.6<0;1,0>:ud    r4.12<0;1,0>:uw  {A@1}
(W)     mach (1|M0)              r7.0<1>:ud    r2.6<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r11.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r6.0<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,I@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.0<0;1,0>:d     9:w               {Compacted,I@3}
(W)     add (1|M0)               r3.1<1>:ud    r8.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted,I@2}
(W)     shr (1|M0)               r3.3<1>:ud    r3.0<0;1,0>:ud    23:w              
(W)     addc (1|M0)              r9.0<1>:ud    r3.2<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     shl (1|M0)               r3.4<1>:d     r3.1<0;1,0>:d     9:w               {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r3.5<1>:d     r3.4<0;1,0>:d     r3.3<0;1,0>:d    {I@2}
        addc (8|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     add3 (1|M0)              r3.6<1>:ud    r10.0<0;0>:ud     r3.5<0;0>:ud      r4.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r19.0<1>:d    r1.0<1;1,0>:uw                  
        add3 (8|M0)              r82.0<1>:ud   acc0.0<1;0>:ud    r3.6<0;0>:ud      r11.0<1>:ud      {I@3}
        shl (8|M0)               r20.0<1>:d    r19.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M0)               r15.1<2>:ud   r82.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r15.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (8|M0)          r17      r15     null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        mul (8|M0)               r18.0<1>:f    r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,$3.dst}
        send.slm (8|M0)          null     r20     r18:1   0x0            0x02000504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r21      r2      null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r22.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r22.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r21.0<1;1,0>:ud                  {$5.dst}
(W)     send.gtwy (1|M0)         null     r22     null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x40:uw             
(~f0.0) goto (8|M0)                          L832                  L832                
L760:
        or (8|M0)                r23.0<1>:d    r20.0<1;1,0>:d    256:w               {Compacted}
        send.slm (8|M0)          r25      r20     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r24      r23     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$7.dst}
        send.slm (8|M0)          null     r20     r25:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
L832:
        join (8|M0)                          L848                                
L848:
(W)     send.slm (1|M0)          r26      r2      null:0  0x0            0x0210001F           {$10} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r27.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r27.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r26.0<1;1,0>:ud                  {$10.dst}
(W)     send.gtwy (1|M0)         null     r27     null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f1.1) goto (8|M0)                          L1040                  L1040                
L968:
        or (8|M0)                r28.0<1>:d    r20.0<1;1,0>:d    128:w               {Compacted}
        send.slm (8|M0)          r30      r20     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r29      r28     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               r30.0<1>:f    r30.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$12.dst}
        send.slm (8|M0)          null     r20     r30:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L1040:
        join (8|M0)                          L1056                                
L1056:
(W)     send.slm (1|M0)          r31      r2      null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r32.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r32.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r31.0<1;1,0>:ud                  {$15.dst}
(W)     send.gtwy (1|M0)         null     r32     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x10:uw             
(~f1.0) goto (8|M0)                          L1248                  L1248                
L1176:
        or (8|M0)                r33.0<1>:d    r20.0<1;1,0>:d    64:w               {Compacted}
        send.slm (8|M0)          r35      r20     null:0  0x0            0x02100500           {$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r34      r33     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$1.dst}
        send.slm (8|M0)          null     r20     r35:1   0x0            0x02000504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32.a32
L1248:
        join (8|M0)                          L1264                                
L1264:
(W)     send.slm (1|M0)          r36      r2      null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r37.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r37.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r36.0<1;1,0>:ud                  {$7.dst}
(W)     send.gtwy (1|M0)         null     r37     null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1456                  L1456                
L1384:
        or (8|M0)                r38.0<1>:d    r20.0<1;1,0>:d    32:w               {Compacted}
        send.slm (8|M0)          r40      r20     null:0  0x0            0x02100500           {$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r39      r38     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$10.dst}
        send.slm (8|M0)          null     r20     r40:1   0x0            0x02000504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32.a32
L1456:
        join (8|M0)                          L1472                                
L1472:
(W)     send.slm (1|M0)          r41      r2      null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r42.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r42.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r41.0<1;1,0>:ud                  {$15.dst}
(W)     send.gtwy (1|M0)         null     r42     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x4:uw             
(~f1.1) goto (8|M0)                          L1664                  L1664                
L1592:
        or (8|M0)                r43.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted}
        send.slm (8|M0)          r45      r20     null:0  0x0            0x02100500           {$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r44      r43     null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,$3.dst}
        send.slm (8|M0)          null     r20     r45:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L1664:
        join (8|M0)                          L1680                                
L1680:
(W)     send.slm (1|M0)          r46      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r47.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r47.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r46.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r47     null:0  0x0            0x02000004           {A@2,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x2:uw             
(~f1.0) goto (8|M0)                          L1840                  L1840                
L1800:
        send.slm (8|M0)          r48      r20     null:0  0x0            0x02302500           {$3} // wr:1+0, rd:3; load.slm.d32x3.a32
        add (8|M0)               r51.0<1>:f    r48.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$3.dst}
        send.slm (8|M0)          null     r20     r51:1   0x0            0x02000504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32.a32
L1840:
        join (8|M0)                          L1856                                
L1856:
(W)     send.slm (1|M0)          r52      r2      null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r53.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r53.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r52.0<1;1,0>:ud                  {$12.dst}
(W)     send.gtwy (1|M0)         null     r53     null:0  0x0            0x02000004           {A@2,$3} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(~f0.1) goto (8|M0)                          L2056                  L2056                
L1976:
(W)     mov (1|M0)               r54.0<1>:ud   0x4:uw                             
        send.slm (8|M0)          r56      r20     null:0  0x0            0x02100500           {$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r55      r54     null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               r56.0<1>:f    r56.0<1;1,0>:f    r55.0<0;1,0>:f   {Compacted,$12.dst}
        send.slm (8|M0)          null     r20     r56:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2056:
        join (8|M0)                          L2072                                
L2072:
(W)     send.slm (1|M0)          r57      r2      null:0  0x0            0x0210001F           {$14} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r58.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r58.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r57.0<1;1,0>:ud                  {$14.dst}
(W)     send.gtwy (1|M0)         null     r58     null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        addc (8|M0)              r63.0<1>:ud   r4.2<0;1,0>:ud    r20.0<1;1,0>:ud  {AccWrEn,Compacted}
(W)     mov (1|M0)               r60.0<1>:ud   0x0:uw                             
        mov (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     send.slm (1|M0)          r59      r60     null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
        add (8|M0)               r65.1<2>:ud   r64.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@1}
        mov (8|M0)               r65.0<2>:d    r63.0<1;1,0>:d                  
        xor (8|M0)               r61.0<1>:d    r20.0<1;1,0>:d    256:w               {Compacted}
        send.ugm (8|M0)          r67      r65     null:0  0x0            0x04100580           {A@2,$5} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mul (1|M0)               r3.7<1>:f     r59.0<0;1,0>:f    0.0078125:f               {Compacted,$4.dst}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r5.1<1>:f     r3.7<0;1,0>:f     r4.7<0;1,0>:f    {F@1}
(W)     math.rsqt (1|M0)         r5.2<1>:f     r5.1<0;1,0>:f                    {@1,$6}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r5.2<0;1,0>:f    {Compacted,$6.dst}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r67.0<1;1,0>:f   {Compacted,$5.dst}
(W)     send.slm (1|M0)          r69      r2      null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r70.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r70.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r69.0<1;1,0>:ud                  {$8.dst}
(W)     send.gtwy (1|M0)         null     r70     null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (8|M0)          null     r20     r68:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r71      r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r72.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r72.10<1>:ub  r2.11<0;1,0>:ub                  {F@1}
(W)     mov (8|M0)               null<1>:ud    r71.0<1;1,0>:ud                  {$11.dst}
(W)     send.gtwy (1|M0)         null     r72     null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (2|M0)               r75.0<1>:ud   r4.4<1;1,0>:ud                  
        and (8|M0)               r73.0<1>:d    r19.0<1;1,0>:d    63:w               {Compacted}
(W)     send.ugm (1|M0)          r74      r75     null:0  0x0            0x02108580           {A@2,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        mov (8|M0)               r76.0<1>:f    r73.0<1;1,0>:ud                  {Compacted,I@1}
(W)     math.log (1|M0)          r5.5<1>:f     r5.0<0;1,0>:f                    {$1}
        mul (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    -2.0:f               {Compacted,F@1}
        send.slm (8|M0)          r78      r61     null:0  0x0            0x02100500           {$7} // wr:1+0, rd:1; load.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0078125:f               {Compacted}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        mul (8|M0)               r76.0<1>:f    acc0.0<1;1,0>:f   r5.5<0;1,0>:f    {Compacted,$1.dst}
        math.exp (8|M0)          r77.0<1>:f    r76.0<1;1,0>:f                   {@1,$3}
(f0.0)  mov (8|M0)               r78.0<1>:f    -r78.0<1;1,0>:f                  {$7.dst}
(W)     add (1|M0)               r5.3<1>:d     r74.0<0;1,0>:d    r2.6<0;1,0>:d    {$15.dst}
(W)     mov (1|M0)               r5.4<1>:f     r5.3<0;1,0>:ud                   {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r77.0<1>:f    r77.0<1;1,0>:f    r5.4<0;1,0>:f    {Compacted,F@1}
        math.sin (8|M0)          r79.0<1>:f    r77.0<1;1,0>:f                   {@1,$12}
        math.cos (8|M0)          r80.0<1>:f    r77.0<1;1,0>:f                   {$14}
        mul (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               r81.0<1>:f    acc0.0<1;0>:f     r80.0<1;0>:f      r68.0<1>:f       {$14.dst}
        send.ugm (8|M0)          null     r15     r81:1   0x0            0x04000584           {A@1,$2} // wr:2+1, rd:0; store.ugm.d32.a64
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2800:
(W)     mov (16|M0)              null<1>:ud    0xE174D0B5:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD954DC2A:ud                             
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
