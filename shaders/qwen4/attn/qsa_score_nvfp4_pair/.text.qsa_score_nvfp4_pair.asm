// Two query rows share each pooled-key load/decode; all sums retain qsa_score_nvfp4's order.
// E4M3 queries in FP32 have zero low halves: packing their upper halves is lossless.
// The query vectors are repacked into contiguous SIMD8 BF16 operands. Mixed mul/mad
// reads those exact values directly and accumulates in FP32; no value is rounded.
// Key word mapping: hardware SIMD8 lane l reads words l, l+8, l+16, l+24.
// After query packing, r4's upper half is free and holds the active group count.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     sync.nop                             null                             {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r72.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r3.7<1>:f     r72.7<0;1,0>:f                   {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                   
(W)     shl (1|M0)               r4.0<1>:d     r3.7<0;1,0>:d     5:w               {F@1}
(W)     shl (1|M0)               r3.4<1>:d     r3.7<0;1,0>:d     1:w              
(W)     mov (1|M0)               r6.0<1>:f     r4.0<0;1,0>:f                    {I@2}
(W)     add (1|M0)               r3.3<1>:d     r3.4<0;1,0>:d     1:w               {I@1}
(W)     send.ugm (1|M0)          r5       r6      null:0  a0.0        0x22108500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.3<0;1,0>:ud    r2.2<0;1,0>:ud   {I@1}
(W)     mov (1|M0)               r4.1<1>:d     r5.0<0;1,0>:d                    {$0.dst}
(f1.0)  goto (8|M0)                          L336                  L336                
L304:
(W)     mov (1|M0)               r3.2<1>:d     0:w                              
        goto (8|M0)                          L336                  L448                
L336:
        join (8|M0)                          L448                                
L352:
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                   
(W)     add (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:d     16:w              
(W)     sync.nop                             null                             {I@1}
(W)     send.ugm (1|M0)          r4       r6      null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w               {$0.dst}
(W)     shr (1|M0)               r3.2<1>:ud    r3.1<0;1,0>:ud    2:w               {I@1}
L448:
        join (8|M0)                          L464                                
L464:
(W)     add (1|M0)               r3.1<1>:d     r4.1<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud   {I@3}
(W)     shr (1|M0)               r5.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@2}
(W&f1.1) cmp (8|M0)   (le)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r2.0<0;1,0>:ud   {I@1}
(f1.1)  goto (8|M0)                          L16208                  L16208                
L544:
(W)     mov (1|M0)               r4.0<1>:f     r5.0<0;1,0>:f                   
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w               {F@1}
(W)     cmp (1|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     shr (1|M0)               r4.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@2}
(W)     add (1|M0)               r3.1<1>:d     r4.0<0;1,0>:d     1:w              
(W)     shr (1|M0)               r3.1<1>:ud    r3.1<0;1,0>:ud    2:w               {I@1}
(W&~f0.0) sel (1|M0)             r3.5<1>:d     r3.2<0;1,0>:d     0:w              
(W)     cmp (1|M0)    (le)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r2.0<0;1,0>:ud   {I@2}
(W)     shl (1|M0)               r3.1<1>:d     r3.7<0;1,0>:d     8:w              
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W&~f0.1) sel (1|M0)             r3.6<1>:d     r4.1<0;1,0>:d     0:w               {I@7}
(W)     sel (1|M0)    (ge)f0.0   r4.2<1>:ud    r3.5<0;1,0>:ud    r3.6<0;1,0>:ud   {I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    0xB:ud              {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.2<1>:ud    r4.2<0;1,0>:ud    0x1:ud              {I@1}
(W)     sel (1|M0)    (le)f0.0   r4.2<1>:ud    r4.2<0;1,0>:ud    0x8:ud              {I@1}
(W)     sel (1|M0)    (le)f0.0   r4.2<1>:ud    r4.2<0;1,0>:ud    r2.3<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r72.1<0;1,0>:ud   r4.2<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L16208                  L16208                
L848:
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        or (8|M0)                acc0.0<1>:d   r3.1<0;1,0>:d     r4.0<1;1,0>:uw   {I@1}
(W)     mov (1|M0)               r3.1<1>:f     -qnan(0x3F0000):f                               {I@1}
        shl (8|M0)               r64.0<1>:d    acc0.0<1;1,0>:d   4:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r68      r64     null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.0) goto (8|M0)                          L1056                  L1056                
L1008:
        mov (8|M0)               r127.0<1>:d   0:w                              
        mov (8|M0)               r126.0<1>:d   0:w                              
        goto (8|M0)                          L1056                  L1200                
L1056:
        join (8|M0)                          L1200                                
L1072:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    2048:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r127.0<1>:ud  acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       {F@1} // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r126.0<1>:ud  acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1200:
        join (8|M0)                          L16208                                
L1216:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    128:w              
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r60      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.1) goto (8|M0)                          L1392                  L1392                
L1344:
        mov (8|M0)               r84.0<1>:d    0:w                              
        mov (8|M0)               r83.0<1>:d    0:w                              
        goto (8|M0)                          L1392                  L1536                
L1392:
        join (8|M0)                          L1536                                
L1408:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    2176:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r84.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r83.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1536:
        join (8|M0)                          L16208                                
L1552:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    256:w              
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r56      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.0) goto (8|M0)                          L1728                  L1728                
L1680:
        mov (8|M0)               r82.0<1>:d    0:w                              
        mov (8|M0)               r81.0<1>:d    0:w                              
        goto (8|M0)                          L1728                  L1872                
L1728:
        join (8|M0)                          L1872                                
L1744:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    2304:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r5       r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r82.0<1>:ud   acc0.0<1;0>:ud    r6.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r81.0<1>:ud   acc0.0<1;0>:ud    r8.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L1872:
        join (8|M0)                          L16208                                
L1888:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    384:w              
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r52      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.1) goto (8|M0)                          L2064                  L2064                
L2016:
        mov (8|M0)               r80.0<1>:d    0:w                              
        mov (8|M0)               r79.0<1>:d    0:w                              
        goto (8|M0)                          L2064                  L2208                
L2064:
        join (8|M0)                          L2208                                
L2080:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2432:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r80.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r79.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2208:
        join (8|M0)                          L16208                                
L2224:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    512:w              
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r48      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.0) goto (8|M0)                          L2400                  L2400                
L2352:
        mov (8|M0)               r78.0<1>:d    0:w                              
        mov (8|M0)               r77.0<1>:d    0:w                              
        goto (8|M0)                          L2400                  L2544                
L2400:
        join (8|M0)                          L2544                                
L2416:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    2560:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r78.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r77.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2544:
        join (8|M0)                          L16208                                
L2560:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    640:w              
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r44      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.1) goto (8|M0)                          L2736                  L2736                
L2688:
        mov (8|M0)               r76.0<1>:d    0:w                              
        mov (8|M0)               r75.0<1>:d    0:w                              
        goto (8|M0)                          L2736                  L2880                
L2736:
        join (8|M0)                          L2880                                
L2752:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2688:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r76.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r75.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L2880:
        join (8|M0)                          L16208                                
L2896:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    768:w              
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r40      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.0) goto (8|M0)                          L3072                  L3072                
L3024:
        mov (8|M0)               r74.0<1>:d    0:w                              
        mov (8|M0)               r73.0<1>:d    0:w                              
        goto (8|M0)                          L3072                  L3216                
L3072:
        join (8|M0)                          L3216                                
L3088:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2816:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r74.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r73.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3216:
        join (8|M0)                          L16208                                
L3232:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    896:w              
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r36      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.1) goto (8|M0)                          L3408                  L3408                
L3360:
        mov (8|M0)               r86.0<1>:d    0:w                              
        mov (8|M0)               r85.0<1>:d    0:w                              
        goto (8|M0)                          L3408                  L3552                
L3408:
        join (8|M0)                          L3552                                
L3424:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    2944:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r86.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r85.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3552:
        join (8|M0)                          L16208                                
L3568:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    1024:w              
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r32      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.0) goto (8|M0)                          L3744                  L3744                
L3696:
        mov (8|M0)               r88.0<1>:d    0:w                              
        mov (8|M0)               r87.0<1>:d    0:w                              
        goto (8|M0)                          L3744                  L3888                
L3744:
        join (8|M0)                          L3888                                
L3760:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    3072:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r88.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r87.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L3888:
        join (8|M0)                          L16208                                
L3904:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1152:w              
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r28      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.1) goto (8|M0)                          L4080                  L4080                
L4032:
        mov (8|M0)               r90.0<1>:d    0:w                              
        mov (8|M0)               r89.0<1>:d    0:w                              
        goto (8|M0)                          L4080                  L4224                
L4080:
        join (8|M0)                          L4224                                
L4096:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3200:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r90.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r89.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4224:
        join (8|M0)                          L16208                                
L4240:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1280:w              
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r24      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.0) goto (8|M0)                          L4416                  L4416                
L4368:
        mov (8|M0)               r92.0<1>:d    0:w                              
        mov (8|M0)               r91.0<1>:d    0:w                              
        goto (8|M0)                          L4416                  L4560                
L4416:
        join (8|M0)                          L4560                                
L4432:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3328:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r92.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r91.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4560:
        join (8|M0)                          L16208                                
L4576:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1408:w              
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r20      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.1) goto (8|M0)                          L4752                  L4752                
L4704:
        mov (8|M0)               r94.0<1>:d    0:w                              
        mov (8|M0)               r93.0<1>:d    0:w                              
        goto (8|M0)                          L4752                  L4896                
L4752:
        join (8|M0)                          L4896                                
L4768:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3456:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r94.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r93.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L4896:
        join (8|M0)                          L16208                                
L4912:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r4.0<1>:d     r64.0<1;1,0>:d    1536:w              
(W)     cmp (8|M0)    (le)f0.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r16      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.0) goto (8|M0)                          L5088                  L5088                
L5040:
        mov (8|M0)               r96.0<1>:d    0:w                              
        mov (8|M0)               r95.0<1>:d    0:w                              
        goto (8|M0)                          L5088                  L5232                
L5088:
        join (8|M0)                          L5232                                
L5104:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        or (8|M0)                r8.0<1>:d     r64.0<1;1,0>:d    3584:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r96.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r95.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L5232:
        join (8|M0)                          L16208                                
L5248:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1664:w              
(W)     cmp (8|M0)    (le)f1.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r12      r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.1) goto (8|M0)                          L5424                  L5424                
L5376:
        mov (8|M0)               r98.0<1>:d    0:w                              
        mov (8|M0)               r97.0<1>:d    0:w                              
        goto (8|M0)                          L5424                  L5568                
L5424:
        join (8|M0)                          L5568                                
L5440:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r8.0<1>:d     r64.0<1;1,0>:d    3712:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r8      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r98.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r97.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L5568:
        join (8|M0)                          L16208                                
L5584:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r4.0<1>:d     r64.0<1;1,0>:d    1792:w              
(W)     cmp (8|M0)    (le)f1.0   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r8       r4      null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f1.0) goto (8|M0)                          L5760                  L5760                
L5712:
        mov (8|M0)               r100.0<1>:d   0:w                              
        mov (8|M0)               r99.0<1>:d    0:w                              
        goto (8|M0)                          L5760                  L5904                
L5760:
        join (8|M0)                          L5904                                
L5776:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    3840:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r4       r65     null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r4.0<1;1,0>:ud    16:w               {$0.dst}
        bfn.0xEA (8|M0)          r100.0<1>:ud  acc0.0<1;0>:ud    r5.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    16:w              
        bfn.0xEA (8|M0)          r99.0<1>:ud   acc0.0<1;0>:ud    r7.0<1;0>:ud      r3.1<0>:ud       // s0|s1&s2
L5904:
        join (8|M0)                          L16208                                
L5920:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r65.0<1>:d    r64.0<1;1,0>:d    1920:w              
(W)     cmp (8|M0)    (le)f0.1   null<1>:ud    r3.2<0;1,0>:ud    r2.0<0;1,0>:ud  
(W)     sync.nop                             null                             {I@2}
        send.ugm (8|M0)          r4       r65     null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(~f0.1) goto (8|M0)                          L6096                  L6096                
L6048:
        mov (8|M0)               r102.0<1>:d   0:w                              
        mov (8|M0)               r101.0<1>:d   0:w                              
        goto (8|M0)                          L6096                  L6240                
L6096:
        join (8|M0)                          L6240                                
L6112:
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                   
        add (8|M0)               r101.0<1>:d   r64.0<1;1,0>:d    3968:w              
(W)     sync.nop                             null                             {I@1}
        send.ugm (8|M0)          r64      r101    null:0  a0.0        0x22403500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shr (8|M0)               acc0.0<1>:ud  r64.0<1;1,0>:ud   16:w               {$0.dst}
        bfn.0xEA (8|M0)          r102.0<1>:ud  acc0.0<1;0>:ud    r65.0<1;0>:ud     r3.1<0>:ud       // s0|s1&s2
        shr (8|M0)               acc0.0<1>:ud  r66.0<1;1,0>:ud   16:w              
        bfn.0xEA (8|M0)          r101.0<1>:ud  acc0.0<1;0>:ud    r67.0<1;0>:ud     r3.1<0>:ud       // s0|s1&s2
L6240:
        join (8|M0)                          L16208                                
L6256:
        mov (8|M0)               r106.0<1>:uw  r4.1<2;1,0>:uw                  
        mov (8|M0)               r4.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r5.1<2;1,0>:uw                  
        mov (8|M0)               r5.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r6.1<2;1,0>:uw                  
        mov (8|M0)               r6.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r7.1<2;1,0>:uw                  
        mov (8|M0)               r7.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r8.1<2;1,0>:uw                  
        mov (8|M0)               r8.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r9.1<2;1,0>:uw                  
        mov (8|M0)               r9.0<1>:ud    r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r10.1<2;1,0>:uw                 
        mov (8|M0)               r10.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r11.1<2;1,0>:uw                 
        mov (8|M0)               r11.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r12.1<2;1,0>:uw                 
        mov (8|M0)               r12.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r13.1<2;1,0>:uw                 
        mov (8|M0)               r13.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r14.1<2;1,0>:uw                 
        mov (8|M0)               r14.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r15.1<2;1,0>:uw                 
        mov (8|M0)               r15.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r16.1<2;1,0>:uw                 
        mov (8|M0)               r16.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r17.1<2;1,0>:uw                 
        mov (8|M0)               r17.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r18.1<2;1,0>:uw                 
        mov (8|M0)               r18.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r19.1<2;1,0>:uw                 
        mov (8|M0)               r19.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r20.1<2;1,0>:uw                 
        mov (8|M0)               r20.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r21.1<2;1,0>:uw                 
        mov (8|M0)               r21.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r22.1<2;1,0>:uw                 
        mov (8|M0)               r22.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r23.1<2;1,0>:uw                 
        mov (8|M0)               r23.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r24.1<2;1,0>:uw                 
        mov (8|M0)               r24.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r25.1<2;1,0>:uw                 
        mov (8|M0)               r25.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r26.1<2;1,0>:uw                 
        mov (8|M0)               r26.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r27.1<2;1,0>:uw                 
        mov (8|M0)               r27.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r28.1<2;1,0>:uw                 
        mov (8|M0)               r28.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r29.1<2;1,0>:uw                 
        mov (8|M0)               r29.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r30.1<2;1,0>:uw                 
        mov (8|M0)               r30.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r31.1<2;1,0>:uw                 
        mov (8|M0)               r31.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r32.1<2;1,0>:uw                 
        mov (8|M0)               r32.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r33.1<2;1,0>:uw                 
        mov (8|M0)               r33.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r34.1<2;1,0>:uw                 
        mov (8|M0)               r34.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r35.1<2;1,0>:uw                 
        mov (8|M0)               r35.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r36.1<2;1,0>:uw                 
        mov (8|M0)               r36.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r37.1<2;1,0>:uw                 
        mov (8|M0)               r37.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r38.1<2;1,0>:uw                 
        mov (8|M0)               r38.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r39.1<2;1,0>:uw                 
        mov (8|M0)               r39.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r40.1<2;1,0>:uw                 
        mov (8|M0)               r40.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r41.1<2;1,0>:uw                 
        mov (8|M0)               r41.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r42.1<2;1,0>:uw                 
        mov (8|M0)               r42.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r43.1<2;1,0>:uw                 
        mov (8|M0)               r43.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r44.1<2;1,0>:uw                 
        mov (8|M0)               r44.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r45.1<2;1,0>:uw                 
        mov (8|M0)               r45.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r46.1<2;1,0>:uw                 
        mov (8|M0)               r46.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r47.1<2;1,0>:uw                 
        mov (8|M0)               r47.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r48.1<2;1,0>:uw                 
        mov (8|M0)               r48.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r49.1<2;1,0>:uw                 
        mov (8|M0)               r49.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r50.1<2;1,0>:uw                 
        mov (8|M0)               r50.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r51.1<2;1,0>:uw                 
        mov (8|M0)               r51.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r52.1<2;1,0>:uw                 
        mov (8|M0)               r52.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r53.1<2;1,0>:uw                 
        mov (8|M0)               r53.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r54.1<2;1,0>:uw                 
        mov (8|M0)               r54.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r55.1<2;1,0>:uw                 
        mov (8|M0)               r55.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r56.1<2;1,0>:uw                 
        mov (8|M0)               r56.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r57.1<2;1,0>:uw                 
        mov (8|M0)               r57.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r58.1<2;1,0>:uw                 
        mov (8|M0)               r58.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r59.1<2;1,0>:uw                 
        mov (8|M0)               r59.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r60.1<2;1,0>:uw                 
        mov (8|M0)               r60.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r61.1<2;1,0>:uw                 
        mov (8|M0)               r61.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r62.1<2;1,0>:uw                 
        mov (8|M0)               r62.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r63.1<2;1,0>:uw                 
        mov (8|M0)               r63.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r68.1<2;1,0>:uw                 
        mov (8|M0)               r68.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r69.1<2;1,0>:uw                 
        mov (8|M0)               r69.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r70.1<2;1,0>:uw                 
        mov (8|M0)               r70.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r71.1<2;1,0>:uw                 
        mov (8|M0)               r71.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r73.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r73.1<2;1,0>:uw                 
        mov (8|M0)               r73.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r74.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r74.1<2;1,0>:uw                 
        mov (8|M0)               r74.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r75.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r75.1<2;1,0>:uw                 
        mov (8|M0)               r75.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r76.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r76.1<2;1,0>:uw                 
        mov (8|M0)               r76.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r77.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r77.1<2;1,0>:uw                 
        mov (8|M0)               r77.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r78.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r78.1<2;1,0>:uw                 
        mov (8|M0)               r78.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r79.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r79.1<2;1,0>:uw                 
        mov (8|M0)               r79.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r80.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r80.1<2;1,0>:uw                 
        mov (8|M0)               r80.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r81.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r81.1<2;1,0>:uw                 
        mov (8|M0)               r81.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r82.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r82.1<2;1,0>:uw                 
        mov (8|M0)               r82.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r83.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r83.1<2;1,0>:uw                 
        mov (8|M0)               r83.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r84.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r84.1<2;1,0>:uw                 
        mov (8|M0)               r84.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r85.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r85.1<2;1,0>:uw                 
        mov (8|M0)               r85.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r86.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r86.1<2;1,0>:uw                 
        mov (8|M0)               r86.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r87.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r87.1<2;1,0>:uw                 
        mov (8|M0)               r87.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r88.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r88.1<2;1,0>:uw                 
        mov (8|M0)               r88.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r89.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r89.1<2;1,0>:uw                 
        mov (8|M0)               r89.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r90.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r90.1<2;1,0>:uw                 
        mov (8|M0)               r90.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r91.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r91.1<2;1,0>:uw                 
        mov (8|M0)               r91.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r92.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r92.1<2;1,0>:uw                 
        mov (8|M0)               r92.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r93.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r93.1<2;1,0>:uw                 
        mov (8|M0)               r93.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r94.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r94.1<2;1,0>:uw                 
        mov (8|M0)               r94.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r95.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r95.1<2;1,0>:uw                 
        mov (8|M0)               r95.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r96.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r96.1<2;1,0>:uw                 
        mov (8|M0)               r96.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r97.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r97.1<2;1,0>:uw                 
        mov (8|M0)               r97.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r98.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r98.1<2;1,0>:uw                 
        mov (8|M0)               r98.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r99.0<2;1,0>:uw                 
        mov (8|M0)               r106.8<1>:uw  r99.1<2;1,0>:uw                 
        mov (8|M0)               r99.0<1>:ud   r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r100.0<2;1,0>:uw                
        mov (8|M0)               r106.8<1>:uw  r100.1<2;1,0>:uw                
        mov (8|M0)               r100.0<1>:ud  r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r101.0<2;1,0>:uw                
        mov (8|M0)               r106.8<1>:uw  r101.1<2;1,0>:uw                
        mov (8|M0)               r101.0<1>:ud  r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r102.0<2;1,0>:uw                
        mov (8|M0)               r106.8<1>:uw  r102.1<2;1,0>:uw                
        mov (8|M0)               r102.0<1>:ud  r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r126.0<2;1,0>:uw                
        mov (8|M0)               r106.8<1>:uw  r126.1<2;1,0>:uw                
        mov (8|M0)               r126.0<1>:ud  r106.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r106.0<1>:uw  r127.0<2;1,0>:uw                
        mov (8|M0)               r106.8<1>:uw  r127.1<2;1,0>:uw                
        mov (8|M0)               r127.0<1>:ud  r106.0<1;1,0>:ud                 {I@1}
(W)     shl (1|M0)               r3.1<1>:d     r72.1<0;1,0>:d    4:w              
(W)     sel (1|M0)    (ge)f0.0   r3.2<1>:ud    r3.6<0;1,0>:ud    r3.5<0;1,0>:ud  
(W)     shr (1|M0)               r4.4<1>:ud    r3.2<0;1,0>:ud    0xB:ud              {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.4<1>:ud    r4.4<0;1,0>:ud    0x1:ud              {I@1}
(W)     sel (1|M0)    (le)f0.0   r4.4<1>:ud    r4.4<0;1,0>:ud    0x8:ud              {I@1}
(W)     sel (1|M0)    (le)f0.0   r4.4<1>:ud    r4.4<0;1,0>:ud    r2.3<0;1,0>:ud   {I@1}
(W)     cmp (8|M0)    (ge)f0.0   null<1>:ud    r72.1<0;1,0>:ud   r4.4<0;1,0>:ud   {I@1}
(f0.0)  goto (8|M0)                          L16208                  L16208                
L9968:
(W)     add (1|M0)               r3.1<1>:d     r72.8<0;1,0>:ub   r3.1<0;1,0>:d    {I@7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16208                  L16208                
L10016:
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                   
(W)     shl (1|M0)               r103.0<1>:d   r3.1<0;1,0>:d     7:w              
(W)     sync.nop                             null                             {I@1}
(W)     send.ugm (1|M0)          r64      r103    null:0  a0.0        0x2240E500           {ExBSO,$0} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    20:w               {$0.dst}
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    128:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
        and (8|M0)    (eq)f0.1   null<1>:d     r64.0<1;1,0>:d    0x8000:uw             
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {I@2}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    127:w               {F@1}
(~f1.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                 {I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r103.0<1;1,0>:d   127:w               {A@1}
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    12:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r64.0<1;1,0>:d    8388608:d              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
(~f1.0) sel (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {I@1}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                
        cmp (8|M0)    (eq)f0.0   null<1>:d     r103.0<1;1,0>:d   32512:w               {A@1}
        shl (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    4:w              
        cmp (8|M0)    (lt)f0.1   null<1>:d     r64.0<1;1,0>:d    0:w              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r104.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {I@1}
        and (8|M0)               r103.0<1>:d   r64.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r104.0<1>:f   -r104.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r103.0<1;1,0>:d   8323072:d               {A@1}
        shr (8|M0)               r103.0<1>:ud  r64.0<1;1,0>:ud   4:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    2130706432:d              
        and (8|M0)               r103.0<1>:d   r103.0<1;1,0>:d   133169152:d               {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {I@2}
        mul (8|M0)               r103.0<1>:f   r103.0<1;1,0>:f   1.329228e+36:f               {I@2}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    20:w              
(f0.1)  mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                 {A@1}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    128:w               {F@1}
(~f0.0) sel (8|M0)               acc2.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {I@2}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    127:w               {F@1}
(~f1.0) sel (8|M0)               acc3.0<1>:f   r104.0<1;1,0>:f   qnan(0x3FFFFF):f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    12:w              
(~f1.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                 {I@2}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r65.0<1;1,0>:d    0x8000:uw              {F@1}
(~f1.0) sel (8|M0)               r110.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@1}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {I@2}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    4:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r65.0<1;1,0>:d    8388608:d              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r109.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {A@1}
        shr (8|M0)               r64.0<1>:ud   r65.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (lt)f0.1   null<1>:d     r65.0<1;1,0>:d    0:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r108.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r103.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r65.0<1;1,0>:d    2130706432:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    128:w               {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {I@2}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    20:w              
(f0.1)  mov (8|M0)               r103.0<1>:f   -r103.0<1;1,0>:f                 {I@2}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r66.0<1;1,0>:d    0x8000:uw              {F@1}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@2}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    127:w               {F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                  {I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    12:w              
(~f0.0) sel (8|M0)               r107.0<1>:f   r103.0<1;1,0>:f   qnan(0x3FFFFF):f               {I@2}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
(~f1.0) sel (8|M0)               r106.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f              
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    32512:w               {F@1}
(~f0.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    4:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r66.0<1;1,0>:d    8388608:d              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r105.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {A@1}
        shr (8|M0)               r64.0<1>:ud   r66.0<1;1,0>:ud   4:w              
        cmp (8|M0)    (lt)f0.1   null<1>:d     r66.0<1;1,0>:d    0:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r104.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r66.0<1;1,0>:d    2130706432:d               {F@1}
(f0.1)  mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    2130706432:d               {A@1}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    20:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    128:w              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f0.0) sel (8|M0)               r103.0<1>:f   r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    127:w               {F@1}
(~f1.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    127:w               {A@1}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    12:w              
        and (8|M0)    (eq)f1.1   null<1>:d     r67.0<1;1,0>:d    8388608:d              
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@2}
(~f1.0) sel (8|M0)               r66.0<1>:f    r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@2}
        mul (8|M0)               r65.0<1>:f    r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    32512:w               {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r67.0<1;1,0>:d    0x8000:uw              {F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r64.0<1;1,0>:d    32512:w               {I@2}
        shl (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    4:w              
        mul (8|M0)               r117.0<1>:f   r71.0<1;1,0>:bf   acc2.0<1;1,0>:f 
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    133169152:d               {I@1}
(~f0.1) mov (8|M0)               r65.0<1>:f    -r65.0<1;1,0>:f                  {I@3}
        mul (8|M0)               r115.0<1>:f   r64.0<1;1,0>:f    1.329228e+36:f               {I@1}
        and (8|M0)               r64.0<1>:d    r67.0<1;1,0>:d    8323072:d               {F@1}
(~f1.1) mov (8|M0)               r115.0<1>:f   -r115.0<1;1,0>:f                
        cmp (8|M0)    (eq)f1.0   null<1>:d     r64.0<1;1,0>:d    8323072:d               {A@1}
        cmp (8|M0)    (lt)f0.1   null<1>:d     r67.0<1;1,0>:d    0:w              
(~f0.0) sel (8|M0)               r65.0<1>:f    r65.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@1}
(~f1.0) sel (8|M0)               r64.0<1>:f    r115.0<1;1,0>:f   qnan(0x3FFFFF):f              
        shr (8|M0)               r115.0<1>:ud  r67.0<1;1,0>:ud   4:w               {F@1}
        and (8|M0)               r67.0<1>:d    r67.0<1;1,0>:d    2130706432:d              
        and (8|M0)               r115.0<1>:d   r115.0<1;1,0>:d   133169152:d               {I@2}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r67.0<1;1,0>:d    2130706432:d               {A@2}
        mul (8|M0)               r115.0<1>:f   r115.0<1;1,0>:f   1.329228e+36:f               {I@2}
(f0.1)  mov (8|M0)               r115.0<1>:f   -r115.0<1;1,0>:f                 {A@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r70.0<1;0>:bf     acc3.0<1>:f      {F@7}
(~f0.0) sel (8|M0)               r125.0<1>:f   r115.0<1;1,0>:f   qnan(0x3FFFFF):f               {F@2}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r69.0<1;0>:bf     acc1.0<1>:f      {F@2}
        mul (8|M0)               r117.0<1>:f   r126.8<1;1,0>:bf  acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r68.0<1;0>:bf     acc0.0<1>:f      {F@2}
        add (8|M0)               r124.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r126.0<1;0>:bf    acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r127.8<1;0>:bf    acc1.0<1>:f      {F@1}
        mul (8|M0)               r117.0<1>:f   r51.0<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r127.0<1;0>:bf    acc0.0<1>:f      {F@2}
        add (8|M0)               r123.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r50.0<1;0>:bf     acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r49.0<1;0>:bf     acc1.0<1>:f      {F@1}
        mul (8|M0)               r117.0<1>:f   r77.8<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r48.0<1;0>:bf     acc0.0<1>:f      {F@2}
        add (8|M0)               r122.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r77.0<1;0>:bf     acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r78.8<1;0>:bf     acc1.0<1>:f      {F@1}
        mul (8|M0)               r117.0<1>:f   r35.0<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r78.0<1;0>:bf     acc0.0<1>:f      {F@2}
        add (8|M0)               r121.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r34.0<1;0>:bf     acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r33.0<1;0>:bf     acc1.0<1>:f      {F@1}
        mul (8|M0)               r117.0<1>:f   r87.8<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r32.0<1;0>:bf     acc0.0<1>:f      {F@2}
        add (8|M0)               r120.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r87.0<1;0>:bf     acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r88.8<1;0>:bf     acc1.0<1>:f      {F@1}
        mul (8|M0)               r117.0<1>:f   r19.0<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r88.0<1;0>:bf     acc0.0<1>:f      {F@2}
        add (8|M0)               r119.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mad (8|M0)               r67.0<1>:f    r117.0<1;0>:f     r18.0<1;0>:bf     acc3.0<1>:f      {F@3}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r17.0<1;0>:bf     acc1.0<1>:f      {F@1}
        mad (8|M0)               r67.0<1>:f    r67.0<1;0>:f      r16.0<1;0>:bf     acc0.0<1>:f      {F@1}
        add (8|M0)               r118.0<1>:f   r67.0<1;1,0>:f    0.0:f               {F@1}
        mul (8|M0)               acc2.0<1>:f   r95.8<1;1,0>:bf   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r95.0<1;0>:bf     acc3.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r96.8<1;0>:bf     acc1.0<1>:f     
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r96.0<1;0>:bf     acc0.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:bf   r107.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r83.8<1;1,0>:bf   r107.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r62.0<1;0>:bf     r108.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r61.0<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r60.0<1;0>:bf     r110.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r83.0<1;0>:bf     r108.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r47.0<1;1,0>:bf   r107.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r84.8<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               r112.0<1>:f   acc2.0<1;0>:f     r84.0<1;0>:bf     r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:bf     r108.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r75.8<1;1,0>:bf   r107.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               r113.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:bf     r110.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r75.0<1;0>:bf     r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.8<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r76.0<1;0>:bf     r110.0<1>:f     
        add (8|M0)               r114.0<1>:f   r121.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r31.0<1;1,0>:bf   r107.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:bf     r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:bf     r109.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r89.8<1;1,0>:bf   r107.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:bf     r110.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r89.0<1;0>:bf     r108.0<1>:f     
        add (8|M0)               r115.0<1>:f   r120.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.8<1;0>:bf     r109.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:bf   r107.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.0<1;0>:bf     r110.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r14.0<1;0>:bf     r108.0<1>:f     
        add (8|M0)               r116.0<1>:f   r119.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:bf     r110.0<1>:f     
        add (8|M0)               r121.0<1>:f   r118.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r97.8<1;1,0>:bf   r107.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r97.0<1;0>:bf     r108.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.8<1;0>:bf     r109.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r98.0<1;0>:bf     r110.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:bf   r103.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:bf     r104.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r57.0<1;0>:bf     r105.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r81.8<1;1,0>:bf   r103.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:bf     r106.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r81.0<1;0>:bf     r104.0<1>:f     
        add (8|M0)               r67.0<1>:f    acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r82.8<1;0>:bf     r105.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r43.0<1;1,0>:bf   r103.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r112.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r82.0<1;0>:bf     r106.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r42.0<1;0>:bf     r104.0<1>:f     
        add (8|M0)               r107.0<1>:f   acc1.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:bf     r105.0<1>:f     
        add (8|M0)               acc3.0<1>:f   r122.0<1;1,0>:f   r113.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:bf     r106.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   r73.8<1;1,0>:bf   r103.0<1;1,0>:f 
        add (8|M0)               r108.0<1>:f   acc3.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r73.0<1;0>:bf     r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.8<1;0>:bf     r105.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:bf   r103.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r74.0<1;0>:bf     r106.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:bf     r104.0<1>:f     
        add (8|M0)               r109.0<1>:f   r114.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:bf     r105.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:bf     r106.0<1>:f     
        mul (8|M0)               acc1.0<1>:f   r91.8<1;1,0>:bf   r103.0<1;1,0>:f 
        add (8|M0)               r110.0<1>:f   r115.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r91.0<1;0>:bf     r104.0<1>:f     
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.8<1;0>:bf     r105.0<1>:f     
        mul (8|M0)               acc3.0<1>:f   r11.0<1;1,0>:bf   r103.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r92.0<1;0>:bf     r106.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r10.0<1;0>:bf     r104.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:bf      r105.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r8.0<1;0>:bf      r106.0<1>:f     
        mul (8|M0)               acc2.0<1>:f   r99.8<1;1,0>:bf   r103.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r99.0<1;0>:bf     r104.0<1>:f     
        add (8|M0)               r111.0<1>:f   r116.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.8<1;0>:bf    r105.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:bf    r106.0<1>:f     
        add (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:bf   r125.0<1;1,0>:f 
        add (8|M0)               r112.0<1>:f   r121.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r53.0<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r79.8<1;1,0>:bf   r125.0<1;1,0>:f 
        mad (8|M0)               r119.0<1>:f   acc2.0<1;0>:f     r52.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r79.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r80.8<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:bf   r125.0<1;1,0>:f 
        mad (8|M0)               r118.0<1>:f   acc0.0<1;0>:f     r80.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r85.8<1;1,0>:bf   r125.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r85.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r86.8<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:bf   r125.0<1;1,0>:f 
        mad (8|M0)               r116.0<1>:f   acc3.0<1;0>:f     r86.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r22.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r93.8<1;1,0>:bf   r125.0<1;1,0>:f 
        mad (8|M0)               r115.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:bf     r64.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.8<1;0>:bf     r65.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r7.0<1;1,0>:bf    r125.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:bf     r66.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:bf      r64.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r5.0<1;0>:bf      r65.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r4.0<1;0>:bf      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r101.8<1;1,0>:bf  r125.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r101.0<1;0>:bf    r64.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.8<1;0>:bf    r65.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:bf    r66.0<1>:f      
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r119.0<1;1,0>:f  {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
(W)     mov (4|M0)               r65.0<1>:ud   r66.4<1;1,0>:ud                  {F@3}
        add (8|M0)               r67.0<1>:f    r108.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@2}
(W)     add (4|M0)               r65.0<1>:f    r66.0<1;1,0>:f    r65.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r66.0<1>:f    r107.0<1;1,0>:f   r118.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.4<1>:f    r65.0<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (1|M0)               r65.5<1>:f    r65.1<0;1,0>:f    r65.3<0;1,0>:f  
(W)     mov (4|M0)               r65.0<1>:ud   r66.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r3.7<1>:f     r65.4<0;1,0>:f    r65.5<0;1,0>:f  
(W)     add (4|M0)               r65.0<1>:f    r66.0<1;1,0>:f    r65.0<1;1,0>:f   {I@1}
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.4<1>:f    r65.0<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r109.0<1;1,0>:f   r116.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.5<1>:f    r65.1<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r65.2<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     add (1|M0)               r65.1<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.1<1>:f    r65.1<0;1,0>:f    r65.2<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r110.0<1;1,0>:f   r115.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.2<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     add (1|M0)               r65.3<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.0<1>:f    r65.4<0;1,0>:f    r65.5<0;1,0>:f   {F@7}
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r111.0<1;1,0>:f   acc0.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.2<1>:f    r65.2<0;1,0>:f    r65.3<0;1,0>:f  
(W)     add (1|M0)               r65.4<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     add (1|M0)               r65.3<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.4<1>:f    r65.3<0;1,0>:f    r65.4<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     mov (8|M0)               r67.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r67.0<1>:f    r112.0<1;1,0>:f   acc3.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.5<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f  
(W)     add (1|M0)               r65.6<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (4|M0)               r66.0<1>:ud   r67.4<1;1,0>:ud                  {F@1}
(W)     add (1|M0)               r65.3<1>:f    r65.5<0;1,0>:f    r65.6<0;1,0>:f  
(W)     add (4|M0)               r66.0<1>:f    r67.0<1;1,0>:f    r66.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r65.5<1>:f    r66.0<0;1,0>:f    r66.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r65.6<1>:f    r66.1<0;1,0>:f    r66.3<0;1,0>:f  
(W)     mov (8|M0)               r66.0<1>:ud   0x0:ud                              {F@1}
        add (8|M0)               r66.0<1>:f    r120.0<1;1,0>:f   acc2.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r65.6<1>:f    r65.5<0;1,0>:f    r65.6<0;1,0>:f  
(W)     mov (4|M0)               r64.0<1>:ud   r66.4<1;1,0>:ud                  {F@2}
(W)     add (4|M0)               r64.0<1>:f    r66.0<1;1,0>:f    r64.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r64.4<1>:f    r64.0<0;1,0>:f    r64.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r64.5<1>:f    r64.1<0;1,0>:f    r64.3<0;1,0>:f  
(W)     add (1|M0)               r65.5<1>:f    r64.4<0;1,0>:f    r64.5<0;1,0>:f   {F@1}
// Every hardware SIMD8 thread owns one score per query. A scalar predicated
// store writes it once; no lane-zero branch or reconvergence is needed.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.1<0;1,0>:ud    r3.6<0;1,0>:ud  
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r3.7<0;1,0>:f     0.0:f              
(W)     mul (1|M0)               acc0.0<1>:d   r3.4<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     add (1|M0)               r65.7<1>:f    r3.7<0;1,0>:f     0.0:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.1<0;1,0>:f    0.0:f              
(W)     mach (1|M0)              r64.0<1>:d    r3.4<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r65.1<1>:f    r65.7<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.4<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                   
(W)     add (1|M0)               r65.1<1>:f    r65.1<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.6<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r66.0<1>:f    r65.1<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.7<1>:d     r64.0<0;1,0>:d    r3.1<0;1,0>:d    {A@1}
(W)     shl (1|M0)               r64.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@1}
(W)     sync.nop                             null                             {I@1}
(W&f1.0) send.ugm (1|M0)         null     r64     r66:1   a0.0        0x22008504           {ExBSO,$0} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r3.1<0;1,0>:ud    r3.5<0;1,0>:ud   {$0.src}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.0<0;1,0>:f    0.0:f              
(W)     mul (1|M0)               acc0.0<1>:d   r3.3<0;1,0>:d     r2.2<0;1,0>:uw  
(W)     add (1|M0)               r65.0<1>:f    r3.7<0;1,0>:f     0.0:f               {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.2<0;1,0>:f    0.0:f              
(W)     mach (1|M0)              r64.0<1>:d    r3.3<0;1,0>:d     r2.1<0;1,0>:d   
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.3<0;1,0>:f    0.0:f              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                   
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     sel (1|M0)    (ge)f0.0   r3.7<1>:f     r65.5<0;1,0>:f    0.0:f              
(W)     add (1|M0)               r65.0<1>:f    r65.0<0;1,0>:f    r3.7<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.7<1>:d     r64.0<0;1,0>:d    r3.1<0;1,0>:d    {A@1}
(W)     shl (1|M0)               r64.0<1>:ud   r3.7<0;1,0>:d     2:w               {I@1}
(W)     sync.nop                             null                             {I@1}
(W&f0.1) send.ugm (1|M0)         null     r64     r65:1   a0.0        0x22008504           {ExBSO,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L16144:
(W)     shl (1|M0)               r3.7<1>:d     r4.4<0;1,0>:ud    4:w              
(W)     add (1|M0)               r3.1<1>:d     r3.7<0;1,0>:d     r3.1<0;1,0>:d    {I@1}
(W)     sync.nop                             null                             {$1.src}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r3.2<0;1,0>:ud   {I@1}
(W)     sync.allrd                           null
(W)     sync.allwr                           null
(f0.0)  goto.b (8|M0)                        L16208                  L10016                
L16208:
        join (8|M0)                          L16224                                
L16224:
(W)     mov (8|M0)               r112.0<1>:f   r72.0<1;1,0>:f                  
(W)     sync.nop                             null                             {F@1}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,$0} // wr:1+0, rd:0; end of thread
L16272:
(W)     mov (16|M0)              null<1>:ud    0xCE555898:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD204B7F:ud                             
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
(W)     sync.nop                             null                             {A@1}
