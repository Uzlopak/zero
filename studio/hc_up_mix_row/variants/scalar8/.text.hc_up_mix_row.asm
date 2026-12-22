// scalar8: one SIMD8 work-item per channel. It decodes its four Q6_K rows in the shipped order and mixes them
// without SLM or barriers. Not hand-edited: ocloc compiled a throwaway .cl (scalar.cl, intel_reqd_sub_group_size(8)) and this is its disasm.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r55.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r55.1<0;1,0>:d    6:w               {Compacted,A@1}
        add3 (8|M0)              r108.0<1>:d   r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r108.0<1;1,0>:ud  r6.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L5968                  L5968                
L400:
(W)     mov (1|M0)               r7.2<1>:ud    0xB5BFBE8E:ud                              {$3.dst}
(W)     mov (1|M0)               r7.3<1>:f     0xBF317200:f                              
(W)     mov (1|M0)               r7.4<1>:d     0:w                              
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
L456:
(W)     mul (1|M0)               acc0.0<1>:d   r7.4<0;1,0>:d     r6.2<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r2.0<1>:d     r7.4<0;1,0>:d     r6.1<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               r110.0<1>:d   r2.0<0;1,0>:d     r108.0<1;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r7.5<1>:d     0:w                              
        mul (8|M0)               r8.0<1>:ud    r110.0<1;1,0>:ud  0xD4:uw              {I@2}
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        add3 (8|M0)              r9.0<1>:d     r6.3<0;0>:d       r8.0<1;0>:d       208:w               {I@1}
        add (8|M0)               r118.0<1>:d   r6.3<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        send.ugm (8|M0)          r10      r9      null:0  a0.0        0x22100B00           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        mov (8|M0)               r11.0<1>:uw   r10.0<2;1,0>:uw                  {$4.dst}
        mov (8|M0)               r111.0<1>:f   r11.0<1;1,0>:hf                  {I@1}
L624:
(W)     shl (1|M0)               r7.6<1>:d     r7.5<0;1,0>:d     3:w              
(W)     shl (1|M0)               r7.7<1>:d     r7.5<0;1,0>:d     7:w              
(W)     shl (1|M0)               r113.0<1>:d   r7.5<0;1,0>:d     6:w               {Compacted}
(W)     shl (1|M0)               r113.1<1>:d   r7.5<0;1,0>:d     5:w              
(W)     mov (1|M0)               r113.2<1>:d   48:w                              
(W)     mov (1|M0)               r113.3<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r113.4<1>:d   0:w                              
L720:
(W)     shl (1|M0)               r2.0<1>:d     r113.4<0;1,0>:d   3:w               {Compacted,I@1}
(W)     mov (1|M0)               a0.2<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r4.3<1>:d     r113.0<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@2}
(W)     or (1|M0)                r8.0<1>:d     r113.1<0;1,0>:d   r2.0<0;1,0>:d    {Compacted}
        add (8|M0)               r5.0<1>:d     r118.0<1;1,0>:d   r4.3<0;1,0>:d    {Compacted,I@2}
        add3 (8|M0)              r11.0<1>:d    r118.0<1;0>:d     r4.3<0;0>:d       32:w               {F@2}
        send.ugm (8|M0)          r9       r5      null:0  a0.2        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add3 (8|M0)              r10.0<1>:d    r118.0<1;0>:d     r8.0<0;0>:d       128:w              
        send.ugm (8|M0)          r13      r11     null:0  a0.2        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r12      r10     null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     or (1|M0)                r14.0<1>:d    r7.7<0;1,0>:d     r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r15.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted,I@2}
        add3 (8|M0)              r16.0<1>:d    r118.0<1;0>:d     r4.3<0;0>:d       4:w              
(W)     mov (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r18      r16     null:0  a0.2        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r20      r17     null:0  a0.0        0x2210C500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        add3 (8|M0)              r21.0<1>:d    r118.0<1;0>:d     r4.3<0;0>:d       36:w              
        add3 (8|M0)              r19.0<1>:d    r118.0<1;0>:d     r8.0<0;0>:d       132:w              
        send.ugm (8|M0)          r23      r21     null:0  a0.2        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r22      r19     null:0  a0.2        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     add (1|M0)               r24.0<1>:ud   r15.0<0;1,0>:d    128:w              
(W)     or (1|M0)                r26.0<1>:ud   r15.0<0;1,0>:d    132:w              
(W)     send.ugm (1|M0)          r25      r24     null:0  a0.0        0x22108500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r27.0<1>:ud   r15.0<0;1,0>:d    256:w              
(W)     send.ugm (1|M0)          r28      r26     null:0  a0.0        0x22108500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r29      r27     null:0  a0.0        0x22108500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     or (1|M0)                r30.0<1>:ud   r15.0<0;1,0>:d    136:w              
(W)     or (1|M0)                r31.0<1>:ud   r15.0<0;1,0>:d    260:w              
(W)     add (1|M0)               r32.0<1>:ud   r15.0<0;1,0>:d    384:w              
(W)     send.ugm (1|M0)          r33      r30     null:0  a0.0        0x22108500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r36      r31     null:0  a0.0        0x22108500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r32     null:0  a0.0        0x22108500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     shr (1|M0)               r38.0<1>:ud   r113.4<0;1,0>:ud  1:w              
(W)     or (1|M0)                r39.0<1>:ud   r15.0<0;1,0>:d    140:w              
(W)     or (1|M0)                r40.0<1>:ud   r15.0<0;1,0>:d    264:w              
(W)     or (1|M0)                r41.0<1>:ud   r15.0<0;1,0>:d    388:w              
(W)     send.ugm (1|M0)          r44      r39     null:0  a0.0        0x22108500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r40     null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r48      r41     null:0  a0.0        0x22108500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     or (1|M0)                r50.0<1>:ud   r15.0<0;1,0>:d    144:w              
(W)     or (1|M0)                r51.0<1>:ud   r15.0<0;1,0>:d    268:w              
(W)     or (1|M0)                r52.0<1>:ud   r15.0<0;1,0>:d    392:w              
(W)     or (1|M0)                r49.0<1>:d    r7.6<0;1,0>:d     r38.0<0;1,0>:d   {Compacted}
(W)     send.ugm (1|M0)          r53      r50     null:0  a0.0        0x22108500           {ExBSO,A@4,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r56      r51     null:0  a0.0        0x22108500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r57      r52     null:0  a0.0        0x22108500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     or (1|M0)                r59.0<1>:ud   r15.0<0;1,0>:d    148:w              
(W)     or (1|M0)                r60.0<1>:ud   r15.0<0;1,0>:d    272:w              
(W)     or (1|M0)                r61.0<1>:ud   r15.0<0;1,0>:d    396:w              
        add3 (8|M0)              r58.0<1>:d    r118.0<1;0>:d     r49.0<0;0>:d      192:w               {I@4}
(W)     send.ugm (1|M0)          r64      r59     null:0  a0.0        0x22108500           {ExBSO,A@4,$8} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r65      r60     null:0  a0.0        0x22108500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r68      r61     null:0  a0.0        0x22108500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r62      r58     null:0  a0.2        0x22100900           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.2]
(W)     or (1|M0)                r70.0<1>:ud   r15.0<0;1,0>:d    152:w              
(W)     or (1|M0)                r71.0<1>:ud   r15.0<0;1,0>:d    276:w              
(W)     or (1|M0)                r72.0<1>:ud   r15.0<0;1,0>:d    400:w              
        add3 (8|M0)              r69.0<1>:d    r118.0<1;0>:d     r49.0<0;0>:d      194:w              
(W)     send.ugm (1|M0)          r76      r70     null:0  a0.0        0x22108500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r77      r71     null:0  a0.0        0x22108500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r72     null:0  a0.0        0x22108500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r73      r69     null:0  a0.2        0x22100900           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.2]
(W)     or (1|M0)                r81.0<1>:ud   r15.0<0;1,0>:d    156:w              
(W)     or (1|M0)                r83.0<1>:ud   r15.0<0;1,0>:d    280:w              
(W)     or (1|M0)                r84.0<1>:ud   r15.0<0;1,0>:d    404:w              
        add3 (8|M0)              r82.0<1>:d    r118.0<1;0>:d     r49.0<0;0>:d      196:w              
(W)     send.ugm (1|M0)          r85      r81     null:0  a0.0        0x22108500           {ExBSO,A@4,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r88      r83     null:0  a0.0        0x22108500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r89      r84     null:0  a0.0        0x22108500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r86      r82     null:0  a0.2        0x22100900           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.2]
(W)     or (1|M0)                r90.0<1>:ud   r15.0<0;1,0>:d    284:w              
(W)     or (1|M0)                r92.0<1>:ud   r15.0<0;1,0>:d    408:w              
        add3 (8|M0)              r91.0<1>:d    r118.0<1;0>:d     r49.0<0;0>:d      198:w              
(W)     send.ugm (1|M0)          r93      r90     null:0  a0.0        0x22108500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r96      r92     null:0  a0.0        0x22108500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r94      r91     null:0  a0.2        0x22100900           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d8u32.a32.bss[a0.2]
(W)     or (1|M0)                r97.0<1>:ud   r15.0<0;1,0>:d    412:w              
        and (8|M0)               r101.0<2>:b   r9.0<4;1,0>:b     15:w               {$5.dst}
(W)     send.ugm (1|M0)          r100     r97     null:0  a0.0        0x22108500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        and (8|M0)               r105.0<2>:b   r9.1<4;1,0>:b     15:w              
        and (8|M0)               r106.0<2>:b   r13.0<4;1,0>:b    15:w               {$6.dst}
        shl (8|M0)               r102.0<1>:d   r12.0<4;1,0>:ub   4:w               {$7.dst}
        mov (8|M0)               r104.0<1>:d   r101.0<2;1,0>:ub                 {I@4}
        and (8|M0)               r8.0<2>:b     r9.2<4;1,0>:b     15:w              
        shr (8|M0)               r19.0<2>:ub   r9.0<4;1,0>:ub    4:w               {$11.src}
        and (8|M0)               r17.0<2>:b    r13.1<4;1,0>:b    15:w               {$9.src}
        shl (8|M0)               r107.0<1>:d   r12.1<4;1,0>:ub   4:w              
        shl (8|M0)               r10.0<1>:d    r12.0<4;1,0>:ub   2:w              
        mov (8|M0)               r5.0<1>:d     r105.0<2;1,0>:ub                 {I@7}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r16.0<1>:d    r106.0<2;1,0>:ub                 {I@7}
        bfn.0xF8 (8|M0)          r104.0<1>:ud  r102.0<1;0>:ud    r113.2<0;0>:ud    r104.0<1>:ud     {I@7} // s0&s1|s2
        and (8|M0)               r34.0<2>:b    r9.3<4;1,0>:b     15:w              
        shr (8|M0)               r46.0<2>:ub   r9.1<4;1,0>:ub    4:w              
        and (8|M0)               r41.0<2>:b    r13.2<4;1,0>:b    15:w               {$3.src}
        shr (8|M0)               r47.0<2>:ub   r13.0<4;1,0>:ub   4:w              
        shl (8|M0)               r26.0<1>:d    r12.2<4;1,0>:ub   4:w               {$13.src}
        shl (8|M0)               r35.0<1>:d    r12.1<4;1,0>:ub   2:w              
        and (8|M0)               r42.0<2>:b    r12.0<4;1,0>:b    48:w              
        mov (8|M0)               r32.0<1>:d    r8.0<2;1,0>:ub                   {$2.src}
        mov (8|M0)               r43.0<1>:w    r19.0<2;1,0>:b                  
        mov (8|M0)               r40.0<1>:d    r17.0<2;1,0>:ub                  {$1.src}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r107.0<1;0>:ud    r113.2<0;0>:ud    r5.0<1>:ud       // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r10.0<1;0>:ud     r113.2<0;0>:ud    r16.0<1>:ud      // s0&s1|s2
        add (8|M0)               r104.0<1>:d   r104.0<1;1,0>:d   -32:w               {Compacted}
        shr (8|M0)               r74.0<2>:ub   r9.2<4;1,0>:ub    4:w              
        shl (8|M0)               r54.0<1>:d    r12.3<4;1,0>:ub   4:w              
        shl (8|M0)               r63.0<1>:d    r12.2<4;1,0>:ub   2:w              
        shr (8|M0)               acc0.0<1>:ud  r12.0<4;1,0>:ub   2:w              
        and (8|M0)               r70.0<2>:b    r13.3<4;1,0>:b    15:w               {$12.src}
        and (8|M0)               r71.0<2>:b    r12.1<4;1,0>:b    48:w               {$13.src}
        sync.nop                             null                             {Compacted,$10.src}
        and (8|M0)               r61.0<2>:b    r18.0<4;1,0>:b    15:w               {$8.dst}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (8|M0)               r52.0<1>:f    r20.0<1;1,0>:f                   {Compacted,$9.dst}
        shr (8|M0)               r82.0<2>:ub   r13.1<4;1,0>:ub   4:w               {$1.src}
        mov (8|M0)               r60.0<1>:d    r34.0<2;1,0>:ub                  {$9.src}
        mov (8|M0)               r72.0<1>:w    r46.0<2;1,0>:b                   {$14.src}
        mov (8|M0)               r69.0<1>:d    r41.0<2;1,0>:ub                  {$15.src}
        mov (8|M0)               r81.0<1>:d    r47.0<2;1,0>:ub                  {$0.src}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r26.0<1;0>:ud     r113.2<0;0>:ud    r32.0<1>:ud      // s0&s1|s2
        or (8|M0)                r42.0<2>:b    r42.0<2;1,0>:b    r43.0<1;1,0>:w  
        bfn.0xF8 (8|M0)          r40.0<1>:ud   r35.0<1;0>:ud     r113.2<0;0>:ud    r40.0<1>:ud      // s0&s1|s2
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     -32:w               {Compacted}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r50.0<1>:f    r104.0<1;1,0>:d                  {Compacted,$5.src}
        shl (8|M0)               r99.0<1>:d    r12.3<4;1,0>:ub   2:w              
        and (8|M0)               r95.0<2>:b    r18.1<4;1,0>:b    15:w              
        sync.nop                             null                             {Compacted,$6.src}
        shl (8|M0)               r91.0<1>:d    r22.0<4;1,0>:ub   4:w               {$11.dst}
        shr (8|M0)               r106.0<2>:ub  r9.3<4;1,0>:ub    4:w              
        and (8|M0)               r102.0<2>:b   r23.0<4;1,0>:b    15:w               {$10.dst}
        shr (8|M0)               r8.0<2>:ub    r13.2<4;1,0>:ub   4:w              
        shr (8|M0)               r107.0<1>:ud  r12.1<4;1,0>:ub   2:w              
        mov (8|M0)               r105.0<1>:w   r74.0<2;1,0>:b                  
        mov (8|M0)               r101.0<1>:d   r70.0<2;1,0>:ub                 
        mov (8|M0)               r92.0<1>:d    r61.0<2;1,0>:ub                  {$5.src}
        bfn.0xF8 (8|M0)          r60.0<1>:ud   r54.0<1;0>:ud     r113.2<0;0>:ud    r60.0<1>:ud      // s0&s1|s2
        or (8|M0)                r71.0<2>:b    r71.0<2;1,0>:b    r72.0<1;1,0>:w  
        bfn.0xF8 (8|M0)          r69.0<1>:ud   r63.0<1;0>:ud     r113.2<0;0>:ud    r69.0<1>:ud      // s0&s1|s2
        bfn.0xF8 (8|M0)          r81.0<1>:ud   acc0.0<1;0>:ud    r113.2<0;0>:ud    r81.0<1>:ud      // s0&s1|s2
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r103.0<1>:d   r42.0<2;1,0>:ub   -32:w              
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r90.0<1>:f    r5.0<1;1,0>:d                    {Compacted,$3.src}
        mov (8|M0)               r98.0<1>:f    r16.0<1;1,0>:d                   {Compacted}
        and (8|M0)               r104.0<2>:b   r12.2<4;1,0>:b    48:w               {F@3}
        mad (8|M0)               acc0.0<1>:f   r113.3<0;0>:f     r50.0<1;0>:f      r52.0<0>:f       {Compacted,I@5}
        mov (8|M0)               r5.0<1>:d     r82.0<2;1,0>:ub                  {F@3}
        and (8|M0)               r39.0<2>:b    r12.3<4;1,0>:b    48:w               {$4.src}
        shl (8|M0)               r27.0<1>:d    r22.0<4;1,0>:ub   2:w               {$14.src}
        shl (8|M0)               r15.0<1>:d    r22.1<4;1,0>:ub   4:w              
        and (8|M0)               r17.0<2>:b    r18.2<4;1,0>:b    15:w              
        and (8|M0)               r34.0<2>:b    r23.1<4;1,0>:b    15:w              
        shr (8|M0)               r41.0<2>:ub   r18.0<4;1,0>:ub   4:w              
        mov (8|M0)               r49.0<1>:d    r8.0<2;1,0>:ub                  
        bfn.0xF8 (8|M0)          r101.0<1>:ud  r99.0<1;0>:ud     r113.2<0;0>:ud    r101.0<1>:ud     // s0&s1|s2
        bfn.0xF8 (8|M0)          r92.0<1>:ud   r91.0<1;0>:ud     r113.2<0;0>:ud    r92.0<1>:ud      // s0&s1|s2
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r38.0<1>:d    r71.0<2;1,0>:ub   -32:w              
        add (8|M0)               r69.0<1>:d    r69.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r14.0<1>:f    r32.0<1;1,0>:d                   {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r12.2<4;1,0>:ub   2:w              
        mov (8|M0)               r35.0<1>:f    r103.0<1;1,0>:d                  {Compacted}
        mov (8|M0)               r26.0<1>:f    r40.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r16.0<1>:d    r95.0<2;1,0>:ub                  {F@5}
        mad (8|M0)               acc1.0<1>:f   r113.3<0;0>:f     r98.0<1;0>:f      r25.0<0>:f       {Compacted,$12.dst}
        or (8|M0)                r104.0<2>:b   r104.0<2;1,0>:b   r105.0<1;1,0>:w 
        shr (8|M0)               r50.0<2>:ub   r13.3<4;1,0>:ub   4:w               {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r52.1<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r107.0<1;0>:ud    r113.2<0;0>:ud    r5.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r32.0<1>:d    r102.0<2;1,0>:ub                 {F@5}
        mov (8|M0)               r40.0<1>:w    r106.0<2;1,0>:b                  {F@3}
        shr (8|M0)               r87.0<2>:ub   r18.1<4;1,0>:ub   4:w              
        shl (8|M0)               r59.0<1>:d    r22.2<4;1,0>:ub   4:w              
        and (8|M0)               r84.0<2>:b    r22.0<4;1,0>:b    48:w               {$4.src}
        and (8|M0)               r74.0<2>:b    r23.2<4;1,0>:b    15:w              
        and (8|M0)               r61.0<2>:b    r18.3<4;1,0>:b    15:w              
        mov (8|M0)               r72.0<1>:d    r34.0<2;1,0>:ub                 
        mov (8|M0)               r85.8<1>:w    r41.0<2;1,0>:b                   {$0.dst}
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   -32:w               {Compacted}
        shr (8|M0)               r91.0<1>:ud   r12.3<4;1,0>:ub   2:w              
        add (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r58.0<1>:f    r60.0<1;1,0>:d                   {Compacted,$11.src}
        shl (8|M0)               r71.0<1>:d    r22.1<4;1,0>:ub   2:w              
        mov (8|M0)               r82.0<1>:f    r38.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r70.0<1>:f    r69.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (8|M0)          r49.0<1>:ud   acc2.0<1;0>:ud    r113.2<0;0>:ud    r49.0<1>:ud      // s0&s1|s2
        sync.nop                             null                             {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   r113.3<0;0>:f     r35.0<1;0>:f      r29.0<0>:f       {Compacted,I@1}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r15.0<1;0>:ud     r113.2<0;0>:ud    r16.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r98.0<2>:ub   r23.0<4;1,0>:ub   4:w               {F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r28.0<0>:f       {Compacted,$13.dst}
        add (8|M0)               r83.0<1>:d    r104.0<2;1,0>:ub  -32:w               {$2.src}
        mov (8|M0)               r90.0<1>:f    r81.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r97.0<1>:d    r50.0<2;1,0>:ub                 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r52.2<0>:f       {Compacted}
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     -32:w               {Compacted}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r27.0<1;0>:ud     r113.2<0;0>:ud    r32.0<1>:ud      // s0&s1|s2
        or (8|M0)                r39.0<2>:b    r39.0<2;1,0>:b    r40.0<1;1,0>:w  
        mov (8|M0)               r60.0<1>:d    r17.0<2;1,0>:ub                  {F@7}
        shr (8|M0)               r47.0<1>:ud   r22.0<4;1,0>:ub   2:w              
        shl (8|M0)               r107.0<1>:d   r22.3<4;1,0>:ub   4:w              
        mov (8|M0)               r37.8<1>:w    r87.0<2;1,0>:b                   {$2.dst}
        mov (8|M0)               r8.0<1>:d     r61.0<2;1,0>:ub                 
        or (8|M0)                r84.0<2>:b    r84.0<2;1,0>:b    r85.8<1;1,0>:w  
        mov (8|M0)               r106.0<1>:f   r92.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (8|M0)          r72.0<1>:ud   r71.0<1;0>:ud     r113.2<0;0>:ud    r72.0<1>:ud      // s0&s1|s2
        shr (8|M0)               r38.0<2>:ub   r18.2<4;1,0>:ub   4:w               {F@7}
        and (8|M0)               r29.0<2>:b    r23.3<4;1,0>:b    15:w               {F@5}
        add (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:f      r36.0<0>:f       {Compacted,$0.dst}
        add (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r19.0<1>:f    r101.0<1;1,0>:d                  {Compacted}
        shl (8|M0)               r26.0<1>:d    r22.2<4;1,0>:ub   2:w               {F@6}
        mov (8|M0)               r28.0<1>:d    r74.0<2;1,0>:ub                 
        mov (8|M0)               r34.0<1>:f    r83.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r70.0<1;0>:f      r33.0<0>:f       {Compacted,$15.dst}
        bfn.0xF8 (8|M0)          r97.0<1>:ud   r91.0<1;0>:ud     r113.2<0;0>:ud    r97.0<1>:ud      // s0&s1|s2
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r52.3<0>:f       {Compacted}
        mov (8|M0)               r46.0<1>:f    r5.0<1;1,0>:d                    {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r35.0<1>:d    r39.0<2;1,0>:ub   -32:w              
        bfn.0xF8 (8|M0)          r60.0<1>:ud   r59.0<1;0>:ud     r113.2<0;0>:ud    r60.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r61.0<1>:d    r98.0<2;1,0>:ub                 
        and (8|M0)               r36.0<2>:b    r22.1<4;1,0>:b    48:w               {F@6}
        shr (8|M0)               r63.0<2>:ub   r23.1<4;1,0>:ub   4:w              
        mad (8|M0)               acc3.0<1>:f   r113.3<0;0>:f     r90.0<1;0>:f      r37.0<0>:f       {Compacted}
        shl (8|M0)               r79.0<1>:d    r22.3<4;1,0>:ub   2:w              
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r107.0<1;0>:ud    r113.2<0;0>:ud    r8.0<1>:ud       // s0&s1|s2
        add (8|M0)               r72.0<1>:d    r72.0<1;1,0>:d    -32:w               {Compacted}
        mov (8|M0)               r100.8<1>:w   r38.0<2;1,0>:b                   {$7.dst}
        mov (8|M0)               r81.0<1>:d    r29.0<2;1,0>:ub                 
        shr (8|M0)               r101.0<2>:ub  r18.3<4;1,0>:ub   4:w               {F@6}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r26.0<1;0>:ud     r113.2<0;0>:ud    r28.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r70.0<1>:f    r16.0<1;1,0>:d                   {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r45.0<0>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r19.0<1;0>:f      r44.0<0>:f       {Compacted,$4.dst}
        add (8|M0)               r97.0<1>:d    r97.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r52.4<0>:f       {Compacted}
        mov (8|M0)               r78.0<1>:f    r32.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r95.0<1>:f    r35.0<1;1,0>:d                   {Compacted}
        add (8|M0)               r60.0<1>:d    r60.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r98.0<1>:d    r84.0<2;1,0>:ub   -32:w              
        bfn.0xF8 (8|M0)          r61.0<1>:ud   r47.0<1;0>:ud     r113.2<0;0>:ud    r61.0<1>:ud      // s0&s1|s2
        or (8|M0)                r36.0<2>:b    r36.0<2;1,0>:b    r37.8<1;1,0>:w  
        mov (8|M0)               r5.0<1>:d     r63.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r48.0<0>:f       {Compacted,$3.dst}
        shr (8|M0)               r107.0<1>:ud  r22.1<4;1,0>:ub   2:w              
        shr (8|M0)               r9.0<2>:ub    r23.2<4;1,0>:ub   4:w              
        and (8|M0)               r99.0<2>:b    r22.2<4;1,0>:b    48:w              
        mov (8|M0)               r106.0<1>:f   r49.0<1;1,0>:d                   {Compacted}
        and (8|M0)               r40.0<2>:b    r22.3<4;1,0>:b    48:w              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     -32:w               {Compacted}
        bfn.0xF8 (8|M0)          r81.0<1>:ud   r79.0<1;0>:ud     r113.2<0;0>:ud    r81.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r26.0<1>:f    r72.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r41.0<1>:w    r101.0<2;1,0>:b                 
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    -32:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r70.0<1;0>:f      r52.5<0>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r78.0<1;0>:f      r53.0<0>:f       {Compacted,F@6}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:f      r56.0<0>:f       {Compacted,F@6}
        mov (8|M0)               r14.0<1>:f    r60.0<1;1,0>:d                   {Compacted}
        mov (8|M0)               r38.0<1>:f    r98.0<1;1,0>:d                   {Compacted}
        shr (8|M0)               r47.0<1>:ud   r22.2<4;1,0>:ub   2:w              
        add (8|M0)               r61.0<1>:d    r61.0<1;1,0>:d    -32:w               {Compacted}
        add (8|M0)               r39.0<1>:d    r36.0<2;1,0>:ub   -32:w              
        mov (8|M0)               r46.0<1>:f    r97.0<1;1,0>:d                   {Compacted}
        bfn.0xF8 (8|M0)          r5.0<1>:ud    r107.0<1;0>:ud    r113.2<0;0>:ud    r5.0<1>:ud       {I@7} // s0&s1|s2
        mov (8|M0)               r48.0<1>:d    r9.0<2;1,0>:ub                   {A@7}
        or (8|M0)                r99.0<2>:b    r99.0<2;1,0>:b    r100.8<1;1,0>:w  {I@7}
        shr (8|M0)               r49.0<2>:ub   r23.3<4;1,0>:ub   4:w               {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r106.0<1;0>:f     r57.0<0>:f       {Compacted,$7.dst}
        mov (8|M0)               r59.0<1>:f    r62.0<4;1,0>:b                   {$11.dst}
        shr (8|M0)               r90.0<1>:ud   r22.3<4;1,0>:ub   2:w              
        mov (8|M0)               r58.0<1>:f    r8.0<1;1,0>:d                    {Compacted}
        add (8|M0)               r81.0<1>:d    r81.0<1;1,0>:d    -32:w               {Compacted,I@7}
        or (8|M0)                r40.0<2>:b    r40.0<2;1,0>:b    r41.0<1;1,0>:w   {I@7}
        mov (8|M0)               r66.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r64.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r14.0<1;0>:f      r52.6<0>:f       {Compacted,F@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r65.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r87.0<1>:f    r61.0<1;1,0>:d                   {Compacted,I@7}
        mov (8|M0)               r74.0<1>:f    r39.0<1;1,0>:d                   {Compacted,I@7}
        add (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     -32:w               {Compacted,I@7}
        bfn.0xF8 (8|M0)          r48.0<1>:ud   r47.0<1;0>:ud     r113.2<0;0>:ud    r48.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r75.0<1>:d    r99.0<2;1,0>:ub   -32:w               {I@7}
        mov (8|M0)               r92.0<1>:d    r49.0<2;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r68.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r103.0<1>:f   r73.0<4;1,0>:b                   {$15.dst}
        mul (8|M0)               r59.0<1>:f    r111.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r102.0<1>:f   r81.0<1;1,0>:d                   {Compacted,I@6}
        add (8|M0)               r107.0<1>:d   r40.0<2;1,0>:ub   -32:w               {I@5}
        sync.nop                             null                             {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r66.0<1;0>:f      r76.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r58.0<1;0>:f      r52.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r74.0<1;0>:f      r77.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r10.0<1>:f    r5.0<1;1,0>:d                    {Compacted,I@5}
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    -32:w               {Compacted,I@4}
        mov (8|M0)               r106.0<1>:f   r75.0<1;1,0>:d                   {Compacted,I@4}
        bfn.0xF8 (8|M0)          r92.0<1>:ud   r90.0<1;0>:ud     r113.2<0;0>:ud    r92.0<1>:ud      {I@3} // s0&s1|s2
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r80.0<0>:f       {Compacted}
        mov (8|M0)               r19.0<1>:f    r86.0<4;1,0>:b                  
        mul (8|M0)               r103.0<1>:f   r111.0<1;1,0>:f   r103.0<1;1,0>:f  {Compacted,F@7}
        mov (8|M0)               r18.0<1>:f    r107.0<1;1,0>:d                  {Compacted,I@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r102.0<1;0>:f     r85.0<0>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r112.0<1;0>:f     acc0.0<1;0>:f     r59.0<1>:f       {Compacted}
        mov (8|M0)               r26.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r88.0<0>:f       {Compacted,F@7}
        add (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    -32:w               {Compacted,I@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:f      r89.0<0>:f       {Compacted,$4.dst}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r113.4<0;1,0>:ud  0x3:uw             
        mov (8|M0)               r35.0<1>:f    r94.0<4;1,0>:b                  
        mul (8|M0)               r19.0<1>:f    r111.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r103.0<1>:f      {F@7}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r18.0<1;0>:f      r93.0<0>:f       {Compacted,F@7}
        mov (8|M0)               r34.0<1>:f    r92.0<1;1,0>:d                   {Compacted,I@2}
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r96.0<0>:f       {Compacted,F@7}
        mul (8|M0)               r35.0<1>:f    r111.0<1;1,0>:f   r35.0<1;1,0>:f   {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r19.0<1>:f       {F@6}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r34.0<1;0>:f      r100.0<0>:f      {Compacted,F@4}
        mad (8|M0)               r112.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r35.0<1>:f       {F@3}
(~f1.0) goto (8|M0)                          L5152                  L5152                
L5120:
(W)     add (1|M0)               r113.4<1>:d   r113.4<0;1,0>:d   1:w              
(W)     jmpi                                 L720                                
L5152:
        join (8|M0)                          L5232                                
L5168:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r7.5<0;1,0>:d     0:w              
(~f0.0) goto (8|M0)                          L5232                  L5232                
L5200:
(W)     add (1|M0)               r7.5<1>:d     r7.5<0;1,0>:d     1:w              
(W)     jmpi                                 L624                                
L5232:
        join (8|M0)                          L5904                                
L5248:
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
        shl (8|M0)               r2.0<1>:d     r110.0<1;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r3.0<1>:ud    r7.4<0;1,0>:d     2:w               {$1.dst}
        mul (8|M0)               acc0.0<1>:f   r112.0<1;1,0>:f   -1.442695e+00:f               {F@1}
        send.ugm (8|M0)          r5       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r7.0<0;1,0>:d                    {A@1}
        rndz (8|M0)              r12.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r112.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   -r112.0<1;0>:f    r12.0<1;0>:f      r7.3<0>:f        {Compacted,F@2}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x22108500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r6.7<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r7.2<0>:f        {Compacted}
        math.exp (8|M0)          r20.0<1>:f    r12.0<1;1,0>:f                   {$4}
        send.ugm (8|M0)          r8       r2      null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r112.0<1;1,0>:f   -105.0:f              
        math.exp (8|M0)          r21.0<1>:f    r19.0<1;1,0>:f                   {@2,$6}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$4.dst}
(W)     mov (1|M0)               r25.0<1>:hf   0x1:hf                             
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.1)  mov (8|M0)               r20.0<1>:f    1.0:f                              
(W)     mov (1|M0)               r24.0<1>:f    0x4F800000:f                               {Compacted}
(~f1.0) sel (8|M0)               r22.0<1>:f    r20.0<1;1,0>:f    inf:f               {F@2}
        and (8|M0)    (eq)f1.1   r23.0<1>:d    r22.0<1;1,0>:d    2139095040:d               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r22.0<1;1,0>:d    8388607:d              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r23.0<1;1,0>:d    0:w               {Compacted,I@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r23.0<1;1,0>:ud   0x64000000:ud             
(f0.1)  sel (8|M0)               r28.0<1>:uw   r25.0<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r26.0<1>:f    r24.0<0;1,0>:f    1.0:f              
(f0.0)  sel (8|M0)               r27.0<1>:uw   r25.0<0;1,0>:uw   0x0:uw             
(f1.0)  mov (8|M0)               r26.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r27.0<1;1,0>:uw   r28.0<1;1,0>:uw  {I@1}
        mul (8|M0)               r29.0<1>:f    r22.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,F@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r7.4<0;1,0>:ud    0x3:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r29.0<1>:f    r29.0<1;1,0>:f                   {$7}
(W)     not (1|M0)               f1.1<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r5.0<1;1,0>:f     r6.0<0;1,0>:f    {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r8.0<1;1,0>:f    {Compacted,$5.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {I@1}
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
(f1.1)  mov (8|M0)               r29.0<1>:f    1.0:f                              
        add (8|M0)               r109.0<1>:f   r109.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,F@1}
(~f0.1) goto (8|M0)                          L5904                  L5904                
L5872:
(W)     add (1|M0)               r7.4<1>:d     r7.4<0;1,0>:d     1:w              
(W)     jmpi                                 L456                                
L5904:
        join (8|M0)                          L5968                                
L5920:
(W)     mov (1|M0)               a0.0<1>:ud    r7.1<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r109.0<1;1,0>:f   0.25:f               {Compacted,F@1}
        shl (8|M0)               r3.0<1>:d     r108.0<1;1,0>:d   2:w               {Compacted,$1.dst}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5968:
        join (8|M0)                          L5984                                
L5984:
(W)     mov (8|M0)               r127.0<1>:f   r55.0<1;1,0>:f                   {Compacted,$3.src}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6008:
(W)     mov (16|M0)              null<1>:ud    0xDAFA6A54:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBD01BE48:ud                             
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
