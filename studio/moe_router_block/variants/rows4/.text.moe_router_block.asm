// moe_router_block, 4 rows per subgroup (R=4) instead of 2, same lane order and reduction; compiled by ocloc from a changed .cl, not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r116.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.3<1>:d     r116.1<0;1,0>:d   5:w               {A@1}
(W)     shl (1|M0)               r2.4<1>:d     r116.8<0;1,0>:ub  2:w              
(W)     and (1|M0)               r122.2<1>:d   r1.7<0;1,0>:d     2147483647:d              
(W)     add (1|M0)               r122.1<1>:d   r2.3<0;1,0>:d     r2.4<0;1,0>:d    {I@2}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r122.1<0;1,0>:ud  r122.2<0;1,0>:ud {I@1}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L208:
(W)     add (1|M0)               r2.3<1>:d     r122.2<0;1,0>:d   -1:w              
(W)     or (1|M0)                r122.3<1>:d   r122.1<0;1,0>:d   1:w              
(W)     or (1|M0)                r122.4<1>:d   r122.1<0;1,0>:d   2:w              
(W)     sel (1|M0)    (lt)f0.0   r2.4<1>:ud    r122.1<0;1,0>:ud  r2.3<0;1,0>:ud   {I@3}
(W)     or (1|M0)                r122.5<1>:d   r122.1<0;1,0>:d   3:w              
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r122.3<0;1,0>:ud  r2.3<0;1,0>:ud   {I@4}
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r1.6<0;1,0>:ud    0x80:uw             
(W)     sel (1|M0)    (lt)f0.0   r4.0<1>:ud    r122.4<0;1,0>:ud  r2.3<0;1,0>:ud   {I@5}
(W)     mul (1|M0)               acc0.0<1>:d   r2.4<0;1,0>:d     r1.12<0;1,0>:uw  {I@5}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r122.5<0;1,0>:ud  r2.3<0;1,0>:ud   {I@5}
(W)     mach (1|M0)              r125.0<1>:d   r2.4<0;1,0>:d     r1.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@6}
(W)     mov (8|M0)               r117.0<1>:w   0x76543210:v                              
(W)     mach (1|M0)              r124.0<1>:d   r3.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@7}
(W)     mach (1|M0)              r123.0<1>:d   r4.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r1.12<0;1,0>:uw  {Compacted,I@7}
(W)     add (8|M0)               r117.8<1>:w   r117.0<1;1,0>:w   8:w               {I@5}
(W)     mach (1|M0)              r122.0<1>:d   r5.0<0;1,0>:d     r1.6<0;1,0>:d    {Compacted}
(~f1.0) goto (16|M0)                         L560                  L560                
L480:
        mov (16|M0)              r118.0<1>:ud  0x0:ud                             
        mov (16|M0)              r34.0<1>:ud   0x0:ud                             
        mov (16|M0)              r32.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r30.0<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r2.4<1>:d     0:w                              
        goto (16|M0)                         L560                  L3600                
L560:
        join (16|M0)                         L3600                                
L576:
(W)     cmp (16|M0)   (gt)f1.0   null<1>:d     r1.7<0;1,0>:d     -1:w              
        mov (16|M0)              r120.0<1>:d   r117.0<1;1,0>:uw                 {I@7}
        mov (16|M0)              r118.0<1>:ud  0x0:ud                             
        mov (16|M0)              r34.0<1>:f    0.0:f                               {Compacted,I@7}
        mov (16|M0)              r32.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r30.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r2.3<1>:d     128:w                              
(W)     mov (1|M0)               r2.4<1>:d     0:w                              
L680:
(W)     shl (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     2:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@2}
(W)     add (1|M0)               r5.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw              {$2.src}
(W)     add (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    0x180:uw              {$3.src}
(W)     send.ugm (1|M0)          r36      r3      null:0  a0.0        0x2240E500           {ExBSO,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r40      r4      null:0  a0.0        0x2240E500           {ExBSO,A@3,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r44      r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r6      null:0  a0.0        0x2240E500           {ExBSO,A@1,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(f1.0)  goto (16|M0)                         L2456                  L2456                
L840:
        sync.nop                             null                             {Compacted,$2.src}
        add (16|M0)              r4.0<1>:d     r125.0<0;1,0>:d   r120.0<1;1,0>:d  {Compacted,$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     1:w               {Compacted,I@2}
        add (16|M0)              r12.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted,I@1}
        send.ugm (16|M0)         r8       r6      null:0  a0.0        0x24200B00           {ExBSO,$5} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r14      r12     null:0  a0.0        0x24200B00           {ExBSO,A@1,$6} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r18.0<1>:d    r6.0<1;1,0>:d     64:w               {Compacted}
        send.ugm (16|M0)         r20      r18     null:0  a0.0        0x24200B00           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r4.0<1>:d     r6.0<1;1,0>:d     96:w               {Compacted}
        send.ugm (16|M0)         r24      r4      null:0  a0.0        0x24200B00           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r10.0<1>:d    r8.0<2;1,0>:uw                   {$5.dst}
        shl (16|M0)              r100.0<1>:d   r10.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted}
        send.ugm (16|M0)         r26      r10     null:0  a0.0        0x24200B00           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r16.0<1>:d    r14.0<2;1,0>:uw                  {$6.dst}
        add (16|M0)              r14.0<1>:d    r6.0<1;1,0>:d     160:w               {Compacted}
        mov (16|M0)              r22.0<1>:d    r20.0<2;1,0>:uw                  {$7.dst}
        shl (16|M0)              r102.0<1>:d   r16.0<1;1,0>:d    16:w               {Compacted,I@3}
        send.ugm (16|M0)         r16      r14     null:0  a0.0        0x24200B00           {ExBSO,A@1,$10} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r20.0<1>:d    r6.0<1;1,0>:d     192:w               {Compacted}
        send.ugm (16|M0)         r4       r20     null:0  a0.0        0x24200B00           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r104.0<1>:d   r22.0<1;1,0>:d    16:w               {Compacted}
        add (16|M0)              r22.0<1>:d    r6.0<1;1,0>:d     224:w               {Compacted}
        mov (16|M0)              r8.0<1>:d     r24.0<2;1,0>:uw                  {$8.dst}
        send.ugm (16|M0)         r24      r22     null:0  a0.0        0x24200B00           {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r10.0<1>:d    r124.0<0;1,0>:d   r120.0<1;1,0>:d  {Compacted,$9.src}
        shl (16|M0)              r106.0<1>:d   r8.0<1;1,0>:d     16:w               {Compacted}
        mov (16|M0)              r12.0<1>:d    r26.0<2;1,0>:uw                  {$9.dst}
        shl (16|M0)              r108.0<1>:d   r12.0<1;1,0>:d    16:w               {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    1:w               {Compacted}
        send.ugm (16|M0)         r14      r12     null:0  a0.0        0x24200B00           {ExBSO,A@1,$13} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r6.0<1>:d     r12.0<1;1,0>:d    32:w               {Compacted}
        mov (16|M0)              r18.0<1>:d    r16.0<2;1,0>:uw                  {$10.dst}
        shl (16|M0)              r110.0<1>:d   r18.0<1;1,0>:d    16:w               {Compacted,I@1}
        send.ugm (16|M0)         r18      r6      null:0  a0.0        0x24200B00           {ExBSO,A@1,$14} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r8.0<1>:d     r4.0<2;1,0>:uw                   {$11.dst}
        add (16|M0)              r4.0<1>:d     r12.0<1;1,0>:d    64:w               {Compacted}
        send.ugm (16|M0)         r22      r4      null:0  a0.0        0x24200B00           {ExBSO,A@1,$15} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r10.0<1>:d    r12.0<1;1,0>:d    96:w               {Compacted}
        mov (16|M0)              r28.0<1>:d    r24.0<2;1,0>:uw                  {$12.dst}
        send.ugm (16|M0)         r24      r10     null:0  a0.0        0x24200B00           {ExBSO,A@1,$0} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r112.0<1>:d   r8.0<1;1,0>:d     16:w               {Compacted}
        shl (16|M0)              r114.0<1>:d   r28.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r16.0<1>:d    r14.0<2;1,0>:uw                  {$13.dst}
        shl (16|M0)              r84.0<1>:d    r16.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (16|M0)         r26      r16     null:0  a0.0        0x24200B00           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r20.0<1>:d    r18.0<2;1,0>:uw                  {$14.dst}
        add (16|M0)              r18.0<1>:d    r12.0<1;1,0>:d    160:w               {Compacted}
        shl (16|M0)              r86.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@2}
        send.ugm (16|M0)         r20      r18     null:0  a0.0        0x24200B00           {ExBSO,A@1,$6} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r8.0<1>:d     r22.0<2;1,0>:uw                  {$15.dst}
        shl (16|M0)              r88.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,I@1}
        add (16|M0)              r8.0<1>:d     r12.0<1;1,0>:d    192:w               {Compacted}
        send.ugm (16|M0)         r10      r8      null:0  a0.0        0x24200B00           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r22.0<1>:d    r12.0<1;1,0>:d    224:w               {Compacted}
        mov (16|M0)              r14.0<1>:d    r24.0<2;1,0>:uw                  {$0.dst}
        send.ugm (16|M0)         r24      r22     null:0  a0.0        0x24200B00           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r90.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r6.0<1>:d     r26.0<2;1,0>:uw                  {$5.dst}
        shl (16|M0)              r92.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@1}
        add (16|M0)              r6.0<1>:d     r123.0<0;1,0>:d   r120.0<1;1,0>:d  {Compacted}
        shl (16|M0)              r16.0<1>:d    r6.0<1;1,0>:d     1:w               {Compacted,I@1}
        send.ugm (16|M0)         r18      r16     null:0  a0.0        0x24200B00           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r4.0<1>:d     r20.0<2;1,0>:uw                  {$6.dst}
        shl (16|M0)              r94.0<1>:d    r4.0<1;1,0>:d     16:w               {Compacted,I@1}
        add (16|M0)              r4.0<1>:d     r16.0<1;1,0>:d    32:w               {Compacted}
        send.ugm (16|M0)         r12      r4      null:0  a0.0        0x24200B00           {ExBSO,A@1,$10} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r14.0<1>:d    r10.0<2;1,0>:uw                  {$7.dst}
        add (16|M0)              r10.0<1>:d    r16.0<1;1,0>:d    64:w               {Compacted}
        send.ugm (16|M0)         r22      r10     null:0  a0.0        0x24200B00           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r6.0<1>:d     r16.0<1;1,0>:d    96:w               {Compacted}
        mov (16|M0)              r28.0<1>:d    r24.0<2;1,0>:uw                  {$8.dst}
        send.ugm (16|M0)         r24      r6      null:0  a0.0        0x24200B00           {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r96.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r98.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r20.0<1>:d    r18.0<2;1,0>:uw                  {$9.dst}
        shl (16|M0)              r68.0<1>:d    r20.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r20.0<1>:d    r16.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (16|M0)         r26      r20     null:0  a0.0        0x24200B00           {ExBSO,A@1,$13} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r8.0<1>:d     r12.0<2;1,0>:uw                  {$10.dst}
        shl (16|M0)              r70.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,I@1}
        add (16|M0)              r8.0<1>:d     r16.0<1;1,0>:d    160:w               {Compacted}
        mov (16|M0)              r14.0<1>:d    r22.0<2;1,0>:uw                  {$11.dst}
        send.ugm (16|M0)         r12      r8      null:0  a0.0        0x24200B00           {ExBSO,A@2,$14} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r72.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r14.0<1>:d    r16.0<1;1,0>:d    192:w               {Compacted}
        send.ugm (16|M0)         r6       r14     null:0  a0.0        0x24200B00           {ExBSO,A@1,$15} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r22.0<1>:d    r16.0<1;1,0>:d    224:w               {Compacted}
        mov (16|M0)              r18.0<1>:d    r24.0<2;1,0>:uw                  {$12.dst}
        send.ugm (16|M0)         r24      r22     null:0  a0.0        0x24200B00           {ExBSO,A@1,$0} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r74.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r4.0<1>:d     r26.0<2;1,0>:uw                  {$13.dst}
        shl (16|M0)              r76.0<1>:d    r4.0<1;1,0>:d     16:w               {Compacted,I@1}
        add (16|M0)              r4.0<1>:d     r122.0<0;1,0>:d   r120.0<1;1,0>:d  {Compacted}
        shl (16|M0)              r20.0<1>:d    r4.0<1;1,0>:d     1:w               {Compacted,I@1}
        send.ugm (16|M0)         r8       r20     null:0  a0.0        0x24200B00           {ExBSO,A@1,$5} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r10.0<1>:d    r12.0<2;1,0>:uw                  {$14.dst}
        shl (16|M0)              r78.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r10.0<1>:d    r20.0<1;1,0>:d    32:w               {Compacted}
        mov (16|M0)              r18.0<1>:d    r6.0<2;1,0>:uw                   {$15.dst}
        add (16|M0)              r6.0<1>:d     r20.0<1;1,0>:d    64:w               {Compacted}
        send.ugm (16|M0)         r16      r10     null:0  a0.0        0x24200B00           {ExBSO,A@3,$6} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r22      r6      null:0  a0.0        0x24200B00           {ExBSO,A@1,$7} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        add (16|M0)              r4.0<1>:d     r20.0<1;1,0>:d    96:w               {Compacted}
        mov (16|M0)              r28.0<1>:d    r24.0<2;1,0>:uw                  {$0.dst}
        send.ugm (16|M0)         r24      r4      null:0  a0.0        0x24200B00           {ExBSO,A@1,$8} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r80.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r82.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r12.0<1>:d    r8.0<2;1,0>:uw                   {$5.dst}
        shl (16|M0)              r52.0<1>:d    r12.0<1;1,0>:d    16:w               {Compacted,I@1}
        add (16|M0)              r12.0<1>:d    r20.0<1;1,0>:d    128:w               {Compacted}
        send.ugm (16|M0)         r26      r12     null:0  a0.0        0x24200B00           {ExBSO,A@1,$9} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r14.0<1>:d    r16.0<2;1,0>:uw                  {$6.dst}
        mov (16|M0)              r18.0<1>:d    r22.0<2;1,0>:uw                  {$7.dst}
        shl (16|M0)              r54.0<1>:d    r14.0<1;1,0>:d    16:w               {Compacted,I@2}
        shl (16|M0)              r56.0<1>:d    r18.0<1;1,0>:d    16:w               {Compacted,I@2}
        add (16|M0)              r22.0<1>:d    r20.0<1;1,0>:d    224:w               {Compacted}
        add (16|M0)              r14.0<1>:d    r20.0<1;1,0>:d    160:w               {Compacted}
        add (16|M0)              r18.0<1>:d    r20.0<1;1,0>:d    192:w               {Compacted}
        send.ugm (16|M0)         r16      r14     null:0  a0.0        0x24200B00           {ExBSO,A@2,$10} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        send.ugm (16|M0)         r4       r18     null:0  a0.0        0x24200B00           {ExBSO,A@1,$11} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        mov (16|M0)              r8.0<1>:d     r24.0<2;1,0>:uw                  {$8.dst}
        send.ugm (16|M0)         r24      r22     null:0  a0.0        0x24200B00           {ExBSO,A@1,$12} // wr:2+0, rd:2; load.ugm.d16u32.a32.bss[a0.0]
        shl (16|M0)              r58.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted}
        mov (16|M0)              r10.0<1>:d    r26.0<2;1,0>:uw                  {$9.dst}
        shl (16|M0)              r60.0<1>:d    r10.0<1;1,0>:d    16:w               {Compacted,I@1}
        mov (16|M0)              r6.0<1>:d     r16.0<2;1,0>:uw                  {$10.dst}
        mov (16|M0)              r8.0<1>:d     r4.0<2;1,0>:uw                   {$11.dst}
        shl (16|M0)              r62.0<1>:d    r6.0<1;1,0>:d     16:w               {Compacted,I@2}
        mov (16|M0)              r28.0<1>:d    r24.0<2;1,0>:uw                  {$12.dst}
        shl (16|M0)              r64.0<1>:d    r8.0<1;1,0>:d     16:w               {Compacted,I@3}
        shl (16|M0)              r66.0<1>:d    r28.0<1;1,0>:d    16:w               {Compacted,I@2}
        goto (16|M0)                         L2456                  L2968                
L2456:
        join (16|M0)                         L2968                                
L2472:
(W)     shl (1|M0)               r3.0<1>:d     r125.0<0;1,0>:d   2:w               {Compacted,$4.src}
(W)     shl (1|M0)               r4.0<1>:d     r124.0<0;1,0>:d   2:w               {Compacted,$1.src}
(W)     shl (1|M0)               r5.0<1>:d     r123.0<0;1,0>:d   2:w               {Compacted,$2.src}
(W)     shl (1|M0)               r6.0<1>:d     r122.0<0;1,0>:d   2:w               {Compacted,$3.src}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r3.0<0;1,0>:ud    0x80:uw              {I@5}
(W)     add (1|M0)               r8.0<1>:ud    r3.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r9.0<1>:ud    r3.0<0;1,0>:ud    0x180:uw             
(W)     add (1|M0)               r10.0<1>:ud   r4.0<0;1,0>:ud    0x80:uw              {I@7}
(W)     add (1|M0)               r11.0<1>:ud   r4.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r12.0<1>:ud   r4.0<0;1,0>:ud    0x180:uw             
(W)     add (1|M0)               r13.0<1>:ud   r5.0<0;1,0>:ud    0x80:uw              {I@7}
(W)     add (1|M0)               r14.0<1>:ud   r5.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r15.0<1>:ud   r5.0<0;1,0>:ud    0x180:uw             
(W)     add (1|M0)               r16.0<1>:ud   r6.0<0;1,0>:ud    0x80:uw              {I@7}
(W)     add (1|M0)               r17.0<1>:ud   r6.0<0;1,0>:ud    0x100:uw             
(W)     add (1|M0)               r18.0<1>:ud   r6.0<0;1,0>:ud    0x180:uw             
(W)     send.ugm (1|M0)          r100     r3      null:0  a0.0        0x2240E500           {ExBSO,$13} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r104     r7      null:0  a0.0        0x2240E500           {ExBSO,$14} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r108     r8      null:0  a0.0        0x2240E500           {ExBSO,A@7,$15} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r84      r4      null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r5      null:0  a0.0        0x2240E500           {ExBSO,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r52      r6      null:0  a0.0        0x2240E500           {ExBSO,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r112     r9      null:0  a0.0        0x2240E500           {ExBSO,A@7,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r88      r10     null:0  a0.0        0x2240E500           {ExBSO,A@7,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r92      r11     null:0  a0.0        0x2240E500           {ExBSO,A@7,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r96      r12     null:0  a0.0        0x2240E500           {ExBSO,A@7,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r72      r13     null:0  a0.0        0x2240E500           {ExBSO,A@6,$11} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r14     null:0  a0.0        0x2240E500           {ExBSO,A@5,$12} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r15     null:0  a0.0        0x2240E500           {ExBSO,A@4,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r16     null:0  a0.0        0x2240E500           {ExBSO,A@3,$2} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r60      r17     null:0  a0.0        0x2240E500           {ExBSO,A@2,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r64      r18     null:0  a0.0        0x2240E500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
L2968:
        join (16|M0)                         L3600                                
L2984:
        sync.allwr                           ($4,$13)                
        mad (16|M0)              acc0.0<1>:f   r30.0<1;0>:f      r36.0<1;0>:f      r100.0<1>:f      {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r32.0<1;0>:f      r36.0<1;0>:f      r84.0<1>:f       {Compacted,$0.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$7.src}
        mad (16|M0)              r8.0<1>:f     r34.0<1;0>:f      r36.0<1;0>:f      r68.0<1>:f       {Compacted,$15.src}
        sync.allrd                           ($8,$9)                
        mad (16|M0)              r10.0<1>:f    r118.0<1;0>:f     r36.0<1;0>:f      r52.0<1>:f       {Compacted,$6.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r102.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r86.0<1>:f      
        sync.allrd                           ($1,$2)                
        mad (16|M0)              r16.0<1>:f    r8.0<1;0>:f       r38.0<1;0>:f      r70.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r18.0<1>:f    r10.0<1;0>:f      r38.0<1;0>:f      r54.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r104.0<1>:f      {$1.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r88.0<1>:f       {$8.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mad (16|M0)              r24.0<1>:f    r16.0<1;0>:f      r40.0<1;0>:f      r72.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (16|M0)              r26.0<1>:f    r18.0<1;0>:f      r40.0<1;0>:f      r56.0<1>:f       {Compacted,F@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r106.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r42.0<1;0>:f      r90.0<1>:f      
        mad (16|M0)              r32.0<1>:f    r24.0<1;0>:f      r42.0<1;0>:f      r74.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r34.0<1>:f    r26.0<1;0>:f      r42.0<1;0>:f      r58.0<1>:f       {Compacted,F@4}
(W)     add (1|M0)               r2.6<1>:d     r2.3<0;1,0>:d     128:w              
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r44.0<1;0>:f      r108.0<1>:f      {$15.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r92.0<1>:f       {$9.dst}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (16|M0)              r8.0<1>:f     r32.0<1;0>:f      r44.0<1;0>:f      r76.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r10.0<1>:f    r34.0<1;0>:f      r44.0<1;0>:f      r60.0<1>:f       {Compacted,F@4}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.6<0;1,0>:ud    r1.6<0;1,0>:ud   {I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r110.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r46.0<1;0>:f      r94.0<1>:f      
        mad (16|M0)              r16.0<1>:f    r8.0<1;0>:f       r46.0<1;0>:f      r78.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r18.0<1>:f    r10.0<1;0>:f      r46.0<1;0>:f      r62.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r112.0<1>:f      {$3.dst}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r48.0<1;0>:f      r96.0<1>:f       {$10.dst}
        mad (16|M0)              r24.0<1>:f    r16.0<1;0>:f      r48.0<1;0>:f      r80.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r26.0<1>:f    r18.0<1;0>:f      r48.0<1;0>:f      r64.0<1>:f       {Compacted,F@4}
(W)     add (1|M0)               r124.0<1>:d   r124.0<0;1,0>:d   128:w               {Compacted}
(W)     add (1|M0)               r125.0<1>:d   r125.0<0;1,0>:d   128:w               {Compacted}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   128:w               {Compacted}
(W)     add (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   128:w               {Compacted}
(W)     add (1|M0)               r2.4<1>:d     r2.4<0;1,0>:d     128:w              
(W)     mov (1|M0)               r2.5<1>:d     r2.3<0;1,0>:d                   
        mad (16|M0)              r30.0<1>:f    acc0.0<1;0>:f     r50.0<1;0>:f      r114.0<1>:f     
        mad (16|M0)              r32.0<1>:f    acc2.0<1;0>:f     r50.0<1;0>:f      r98.0<1>:f      
        mad (16|M0)              r34.0<1>:f    r24.0<1;0>:f      r50.0<1;0>:f      r82.0<1>:f       {Compacted,F@4}
        mad (16|M0)              r118.0<1>:f   r26.0<1;0>:f      r50.0<1;0>:f      r66.0<1>:f       {Compacted,F@4}
(f0.1)  goto (16|M0)                         L3600                  L3600                
L3568:
(W)     mov (1|M0)               r2.3<1>:d     r2.6<0;1,0>:d                   
(W)     jmpi                                 L680                                
L3600:
        join (16|M0)                         L5072                                
L3616:
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r2.5<0;1,0>:ud    r1.6<0;1,0>:ud   {I@5}
(~f0.1) goto (16|M0)                         L4072                  L4072                
L3648:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.src}
(W)     shl (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     2:w               {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     shl (1|M0)               r4.0<1>:d     r125.0<0;1,0>:d   2:w               {Compacted,$1.src}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r5.0<1>:d     r124.0<0;1,0>:d   2:w               {Compacted,$2.src}
        sync.allrd                           ($7,$15)                
(W)     send.ugm (1|M0)          r8       r3      null:0  a0.0        0x2220D500           {ExBSO,A@3,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
(W)     shl (1|M0)               r6.0<1>:d     r123.0<0;1,0>:d   2:w               {Compacted,$3.src}
(W)     shl (1|M0)               r7.0<1>:d     r122.0<0;1,0>:d   2:w               {Compacted,$14.src}
(W)     add (1|M0)               r2.5<1>:d     r2.5<0;1,0>:d     16:w              
        sync.allrd                           ($8,$9)                
(W)     send.ugm (1|M0)          r10      r4      null:0  a0.0        0x2220D500           {ExBSO,A@6,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.allrd                           ($10,$11)                
(W)     send.ugm (1|M0)          r12      r5      null:0  a0.0        0x2220D500           {ExBSO,A@5,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.ugm (1|M0)          r14      r6      null:0  a0.0        0x2220D500           {ExBSO,A@3,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r16      r7      null:0  a0.0        0x2220D500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r2.5<0;1,0>:ud    r1.6<0;1,0>:ud   {I@1}
        sync.allwr                           ($13,$14)                
        mad (16|M0)              r30.0<1>:f    r30.0<1;0>:f      r8.0<1;0>:f       r10.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (16|M0)              r32.0<1>:f    r32.0<1;0>:f      r8.0<1;0>:f       r12.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$0.dst}
        mad (16|M0)              r34.0<1>:f    r34.0<1;0>:f      r8.0<1;0>:f       r14.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (16|M0)              r118.0<1>:f   r118.0<1;0>:f     r8.0<1;0>:f       r16.0<1>:f       {Compacted,F@4}
(~f0.0) goto (16|M0)                         L4072                  L4072                
L4008:
(W)     add (1|M0)               r125.0<1>:d   r125.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r124.0<1>:d   r124.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r123.0<1>:d   r123.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r122.0<1>:d   r122.0<0;1,0>:d   16:w               {Compacted}
(W)     add (1|M0)               r2.4<1>:d     r2.4<0;1,0>:d     16:w              
(W)     jmpi                                 L3648                                
L4072:
        join (16|M0)                         L5072                                
L4088:
        sync.allrd                           ($0,$1,$13)                
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$4.src}
        mov (16|M0)              r3.0<1>:ud    r30.0<1;1,0>:ud                  {F@4}
        sync.allrd                           ($2,$5)                
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r117.0<1;1,0>:w   0:w              
        sync.allrd                           ($3,$6)                
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r2.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4352                  L4352                
L4296:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r122.1<0;1,0>:d   2:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4352:
        join (16|M0)                         L5072                                
L4368:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$13.src}
        mov (16|M0)              r3.0<1>:ud    r32.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r122.3<0;1,0>:ud  r122.2<0;1,0>:ud
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r117.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@1}
(~f0.1) goto (16|M0)                         L4592                  L4592                
L4536:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r122.3<0;1,0>:d   2:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4592:
        join (16|M0)                         L5072                                
L4608:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$14.src}
        mov (16|M0)              r3.0<1>:ud    r34.0<1;1,0>:ud                 
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r122.4<0;1,0>:ud  r122.2<0;1,0>:ud
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:w     r117.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L4832                  L4832                
L4776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r122.4<0;1,0>:d   2:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L4832:
        join (16|M0)                         L5072                                
L4848:
(W)     mov (16|M0)              r3.0<1>:ud    0x0:ud                              {$0.src}
        mov (16|M0)              r3.0<1>:ud    r118.0<1;1,0>:ud                
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r122.5<0;1,0>:ud  r122.2<0;1,0>:ud
(W)     add (8|M0)               r5.0<1>:f     r3.0<1;1,0>:f     r4.0<1;1,0>:f    {Compacted,I@2}
(W)     mov (4|M0)               r6.0<1>:ud    r5.4<1;1,0>:ud                   {F@1}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:w     r117.0<1;1,0>:w   0:w              
(W)     add (4|M0)               r7.0<1>:f     r5.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r2.3<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r2.4<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r2.0<1>:f     r2.3<0;1,0>:f     r2.4<0;1,0>:f    {F@1}
(~f1.1) goto (16|M0)                         L5072                  L5072                
L5016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r3.0<1>:ud    r122.5<0;1,0>:d   2:w              
(W)     mov (1|M0)               r4.0<1>:f     r2.0<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r3      r4:1    a0.0        0x22008504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L5072:
        join (16|M0)                         L5088                                
L5088:
(W)     mov (8|M0)               r127.0<1>:f   r116.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5112:
(W)     mov (16|M0)              null<1>:ud    0xEC3E4B6A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x120F6AD3:ud                             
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
