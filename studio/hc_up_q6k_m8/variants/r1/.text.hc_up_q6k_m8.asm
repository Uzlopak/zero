// As ocloc compiled a copy of hc_up_q6k_m8.cl with R = 1 (one row a subgroup, 4 columns a group, grid width / 4): not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     mov (8|M0)               r103.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w               {A@1}
(W)     shl (1|M0)               r104.0<1>:d   r103.1<0;1,0>:d   2:w               {Compacted,I@3}
(f1.0)  goto (8|M0)                          L4624                  L4624                
L344:
(W)     shr (1|M0)               r2.0<1>:ud    r103.8<0;1,0>:ub  2:w               {$0.dst}
(W)     and (1|M0)               r3.0<2>:b     r103.8<0;1,0>:b   3:w               {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.8<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r4.0<1>:d     r2.0<0;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r5.0<1>:d     r3.0<0;1,0>:ub                   {I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add3 (1|M0)              r6.6<1>:d     r4.0<0;0>:d       r104.0<0;0>:d     r5.0<0>:d        {I@2}
        mov (8|M0)               r12.0<1>:w    0x76543210:v                              
(W)     mul (1|M0)               r7.0<1>:d     r6.6<0;1,0>:d     212:w               {Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:w    1:w               {I@2}
(W)     add3 (1|M0)              r8.0<1>:ud    r5.7<0;0>:d       r7.0<0;0>:d       192:w               {I@2}
(W)     add3 (1|M0)              r10.0<1>:ud   r5.7<0;0>:d       r7.0<0;0>:d       208:w              
(W)     send.ugm (1|M0)          r9       r8      null:0  a0.0        0x2210B500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r11      r10     null:0  a0.0        0x22100B00           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
        and (8|M0)               acc0.0<1>:d   r13.0<1;1,0>:d    24:w               {Compacted}
(W)     shl (1|M0)               r25.0<1>:d    r2.0<0;1,0>:d     4:w               {Compacted}
        xor (8|M0)               acc2.0<1>:d   acc0.0<1;1,0>:d   16:w              
(W)     shl (1|M0)               r26.0<1>:d    r5.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r104.1<1>:d   r5.6<0;1,0>:d     -1:w              
(W)     mov (1|M0)               r104.5<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r104.6<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r104.7<1>:d   0:w                              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r12.0<1;1,0>:w    0:w              
        shl (8|M0)               r105.0<1>:d   r12.0<1;1,0>:w    4:w              
(W)     add (1|M0)               r104.3<1>:d   r5.7<0;1,0>:d     r7.0<0;1,0>:d   
(W)     add3 (1|M0)              r104.4<1>:d   r5.7<0;0>:d       r7.0<0;0>:d       128:w              
(W)     or (1|M0)                r104.2<1>:d   r25.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted,I@7}
(W)     mov (4|M0)               r16.0<1>:f    r9.0<1;1,0>:f                    {$3.dst}
(W)     mov (1|M0)               r31.0<1>:f    r11.0<0;1,0>:hf                  {$4.dst}
        shr (8|M0)               r17.0<1>:ud   r16.0<0;1,0>:ud   acc0.0<1;1,0>:d  {F@2}
        shr (8|M0)               r18.0<1>:ud   r16.0<0;1,0>:ud   acc2.0<1;1,0>:d 
        shr (8|M0)               r19.0<1>:ud   r16.1<0;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r20.0<1>:ud   r16.1<0;1,0>:ud   acc2.0<1;1,0>:d 
        shr (8|M0)               r21.0<1>:ud   r16.2<0;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r22.0<1>:ud   r16.2<0;1,0>:ud   acc2.0<1;1,0>:d 
        shr (8|M0)               r23.0<1>:ud   r16.3<0;1,0>:ud   acc0.0<1;1,0>:d 
        shr (8|M0)               r24.0<1>:ud   r16.3<0;1,0>:ud   acc2.0<1;1,0>:d 
        mov (8|M0)               r27.0<1>:f    r17.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r28.0<1>:f    r18.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r29.0<1>:f    r19.0<4;1,0>:b                   {I@6}
        mov (8|M0)               r30.0<1>:f    r20.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r32.0<1>:f    r21.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r33.0<1>:f    r22.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r34.0<1>:f    r23.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r35.0<1>:f    r24.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r106.0<1>:f   r31.0<0;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r107.0<1>:f   r31.0<0;1,0>:f    r28.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r108.0<1>:f   r31.0<0;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r109.0<1>:f   r31.0<0;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r110.0<1>:f   r31.0<0;1,0>:f    r32.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r111.0<1>:f   r31.0<0;1,0>:f    r33.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r112.0<1>:f   r31.0<0;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@7}
        mul (8|M0)               r113.0<1>:f   r31.0<0;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@7}
L1064:
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r104.4<0;1,0>:ud                
(W)     mov (1|M0)               r5.0<1>:ud    r104.3<0;1,0>:ud                
(W)     mul (1|M0)               acc0.0<1>:d   r104.7<0;1,0>:d   r5.10<0;1,0>:uw 
        sync.allrd                           ($5,$6)                
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x2220D500           {ExBSO,A@3,$7} // wr:1+0, rd:2; load.ugm.d32x16t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r7       r5      null:0  a0.0        0x2240E500           {ExBSO,A@2,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mach (1|M0)              r11.0<1>:d    r104.7<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r12.0<1>:d    r11.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     or (1|M0)                r114.0<1>:d   r104.7<0;1,0>:d   1:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r12.0<0;1,0>:d    r105.0<1;1,0>:d  {Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r14.0<1>:ud   r114.0<0;1,0>:ud  r104.1<0;1,0>:ud {I@2}
        send.ugm (8|M0)          r15      r13     null:0  a0.0        0x22403500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r19.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     256:w              
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted,I@2}
        send.ugm (8|M0)          r20      r19     null:0  a0.0        0x22403500           {ExBSO,A@2,$10} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r25.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     128:w              
(W)     mach (1|M0)              r24.0<1>:d    r14.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r26      r25     null:0  a0.0        0x22403500           {ExBSO,A@2,$11} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r31.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     384:w               {F@1}
(W)     shl (1|M0)               r30.0<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@2}
        send.ugm (8|M0)          r32      r31     null:0  a0.0        0x22403500           {ExBSO,A@2,$12} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r37.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     512:w              
        add (8|M0)               r36.0<1>:d    r30.0<0;1,0>:d    r105.0<1;1,0>:d  {Compacted,I@2}
        send.ugm (8|M0)          r42      r37     null:0  a0.0        0x22403500           {ExBSO,A@2,$13} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r38      r36     null:0  a0.0        0x22403500           {ExBSO,A@1,$14} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r47.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     768:w              
        add3 (8|M0)              r46.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     256:w              
        send.ugm (8|M0)          r52      r47     null:0  a0.0        0x22403500           {ExBSO,A@2,$15} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r48      r46     null:0  a0.0        0x22403500           {ExBSO,A@1,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r57.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     640:w              
        add3 (8|M0)              r56.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     128:w              
        send.ugm (8|M0)          r62      r57     null:0  a0.0        0x22403500           {ExBSO,A@2,$3} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r58      r56     null:0  a0.0        0x22403500           {ExBSO,A@1,$4} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r67.0<1>:d    r12.0<0;0>:d      r105.0<1;0>:d     896:w              
        add3 (8|M0)              r66.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     384:w              
        send.ugm (8|M0)          r72      r67     null:0  a0.0        0x22403500           {ExBSO,A@2,$0} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r68      r66     null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r76.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     512:w              
        add3 (8|M0)              r81.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     768:w              
        send.ugm (8|M0)          r77      r76     null:0  a0.0        0x22403500           {ExBSO,A@2,$6} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r82      r81     null:0  a0.0        0x22403500           {ExBSO,A@1,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        add3 (8|M0)              r86.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     640:w              
        add3 (8|M0)              r91.0<1>:d    r30.0<0;0>:d      r105.0<1;0>:d     896:w              
        send.ugm (8|M0)          r87      r86     null:0  a0.0        0x22403500           {ExBSO,A@2,$7} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (8|M0)          r92      r91     null:0  a0.0        0x22403500           {ExBSO,A@1,$8} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        shl (8|M0)               r96.0<1>:d    r3.0<1;1,0>:d     4:w               {Compacted,$7.dst}
        shl (8|M0)               r98.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               r96.0<1>:d    r96.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r100.0<1>:d   r3.0<1;1,0>:d     808464432:d              
        shr (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    4:w               {$8.dst}
        bfn.0xF8 (8|M0)          r97.0<1>:ud   r7.0<1;0>:ud      r104.5<0;0>:ud    r96.0<1>:ud      {I@3} // s0&s1|s2
        shr (8|M0)               r101.0<1>:ud  r3.0<1;1,0>:ud    2:w              
        and (8|M0)               r98.0<1>:d    r98.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r100.0<1>:ud  acc0.0<1;0>:ud    r104.5<0;0>:ud    r100.0<1>:ud     {I@5} // s0&s1|s2
        add (8|M0)               r2.0<1>:d     r97.0<1;1,0>:d    1616928864:d               {I@4}
        shl (8|M0)               r13.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,$9.src}
        shr (8|M0)               acc2.0<1>:ud  r8.0<1;1,0>:ud    4:w              
        and (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r8.0<1;0>:ud      r104.5<0;0>:ud    r98.0<1>:ud      {I@6} // s0&s1|s2
        add (8|M0)               acc0.0<1>:d   r100.0<1;1,0>:d   1616928864:d               {I@6}
        xor (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     -2139062144:d               {I@6}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r101.0<1>:ud  acc2.0<1;0>:ud    r104.5<0;0>:ud    r101.0<1>:ud     {I@5} // s0&s1|s2
        add (8|M0)               acc2.0<1>:d   r11.0<1;1,0>:d    1616928864:d               {I@5}
        xor (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d               {$10.src}
        mov (8|M0)               r24.0<4>:ub   r2.3<4;1,0>:ub                   {I@5}
        shl (8|M0)               r37.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted,$13.src}
        and (8|M0)               r47.0<1>:d    r4.0<1;1,0>:d     808464432:d               {$15.src}
        shr (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    4:w              
        mov (8|M0)               r30.0<4>:ub   r2.2<4;1,0>:ub                  
        sync.nop                             null                             {Compacted,$14.src}
        bfn.0xF8 (8|M0)          r36.0<1>:ud   r9.0<1;0>:ud      r104.5<0;0>:ud    r13.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r101.0<1>:d   r101.0<1;1,0>:d   1616928864:d               {I@7}
        xor (8|M0)               r14.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r31.0<4>:ub   r19.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r25.0<1>:f    r24.0<4;1,0>:b                   {I@7}
        shr (8|M0)               r91.0<1>:ud   r4.0<1;1,0>:ud    2:w               {$8.src}
        mov (8|M0)               r67.0<4>:ub   r2.1<4;1,0>:ub                   {$0.src}
        mov (8|M0)               r81.0<4>:ub   r19.2<4;1,0>:ub                  {$5.src}
        and (8|M0)               r37.0<1>:d    r37.0<1;1,0>:d    808464432:d               {I@7}
        bfn.0xF8 (8|M0)          r47.0<1>:ud   acc0.0<1;0>:ud    r104.5<0;0>:ud    r47.0<1>:ud      {I@7} // s0&s1|s2
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r66.0<1>:f    r30.0<4;1,0>:b                   {I@7}
        add (8|M0)               acc0.0<1>:d   r36.0<1;1,0>:d    1616928864:d               {I@7}
        sync.nop                             null                             {Compacted,$4.src}
        xor (8|M0)               r56.0<1>:d    r101.0<1;1,0>:d   -2139062144:d               {I@7}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r86.0<4>:ub   r14.3<4;1,0>:ub                  {I@7}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r76.0<1>:f    r31.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@3}
        shr (8|M0)               r13.0<1>:ud   r10.0<1;1,0>:ud   4:w              
        mov (8|M0)               r4.0<4>:ub    r14.2<4;1,0>:ub                 
        and (8|M0)               r91.0<1>:d    r91.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r98.0<1>:f    r67.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r100.0<1>:f   r81.0<4;1,0>:b                   {I@7}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r10.0<1;0>:ud     r104.5<0;0>:ud    r37.0<1>:ud      {I@7} // s0&s1|s2
        add (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r101.0<4>:ub  r19.1<4;1,0>:ub                 
        xor (8|M0)               r96.0<1>:d    acc0.0<1;1,0>:d   -2139062144:d              
        mov (8|M0)               r11.0<4>:ub   r56.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r3.0<1>:f     r86.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,A@2}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r66.0<1>:f      
        mov (8|M0)               r30.0<1>:f    r2.0<4;1,0>:b                   
        mov (8|M0)               r46.0<1>:f    r4.0<4;1,0>:b                    {$2.src}
        bfn.0xF8 (8|M0)          r91.0<1>:ud   r13.0<1;0>:ud     r104.5<0;0>:ud    r91.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r81.0<4>:ub   r56.2<4;1,0>:ub                  {F@6}
        mov (8|M0)               r36.0<1>:f    r101.0<4;1,0>:b                 
        mov (8|M0)               r67.0<1>:f    r11.0<4;1,0>:b                   {I@3}
        add (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    1616928864:d               {F@5}
        mul (8|M0)               r37.0<1>:f    r29.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r22.0<1;0>:f      r100.0<1>:f     
        mov (8|M0)               r57.0<4>:ub   r14.1<4;1,0>:ub                  {$3.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r98.0<1>:f      
        mov (8|M0)               r99.0<4>:ub   r96.3<4;1,0>:ub                 
        xor (8|M0)               r97.0<1>:d    r47.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r4.0<1>:f     r19.0<4;1,0>:b                  
        mov (8|M0)               r13.0<4>:ub   r96.2<4;1,0>:ub                 
        add (8|M0)               r91.0<1>:d    r91.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r10.0<1>:f    r81.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r11.0<4>:ub   r56.1<4;1,0>:ub                  {F@6}
        mul (8|M0)               r9.0<1>:f     r35.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$12.dst}
        xor (8|M0)               r86.0<1>:d    acc2.0<1;1,0>:d   -2139062144:d              
        mad (8|M0)               acc2.0<1>:f   r37.0<1;0>:f      r28.0<1;0>:f      r46.0<1>:f       {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r36.0<1>:f      
        mov (8|M0)               r8.0<1>:f     r57.0<4;1,0>:b                  
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r15.0<1;0>:f      r30.0<1>:f      
        mov (8|M0)               r12.0<1>:f    r99.0<4;1,0>:b                  
        mov (8|M0)               r15.0<4>:ub   r97.3<4;1,0>:ub                  {F@2}
        mul (8|M0)               r22.0<1>:f    r41.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$14.dst}
        mov (8|M0)               r19.0<1>:f    r14.0<4;1,0>:b                  
        mov (8|M0)               r47.0<4>:ub   r97.2<4;1,0>:ub                 
        xor (8|M0)               r23.0<1>:d    r91.0<1;1,0>:d    -2139062144:d              
        mov (8|M0)               r21.0<1>:f    r11.0<4;1,0>:b                  
        mov (8|M0)               r31.0<4>:ub   r96.1<4;1,0>:ub                 
        mad (8|M0)               r17.0<1>:f    acc0.0<1;0>:f     r20.0<1;0>:f      r4.0<1>:f       
        mov (8|M0)               r57.0<4>:ub   r86.3<4;1,0>:ub                 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc1.0<1>:f   r104.6<0;0>:f     acc1.0<1;0>:f     r106.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r45.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r25.0<1>:f    r13.0<4;1,0>:b                  
        mov (8|M0)               r37.0<1>:f    r15.0<4;1,0>:b                   {I@5}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       r34.0<1;0>:f      r10.0<1>:f       {Compacted}
        mov (8|M0)               r14.0<1>:f    r47.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r2.0<1>:f     r22.0<1;0>:f      r40.0<1;0>:f      r66.0<1>:f       {Compacted,F@7}
        mov (8|M0)               r11.0<1>:f    r31.0<4;1,0>:b                   {I@2}
        mul (8|M0)               r7.0<1>:f     r51.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r91.0<1>:f    acc2.0<1;0>:f     r26.0<1;0>:f      r19.0<1>:f      
        mov (8|M0)               r101.0<1>:f   r56.0<4;1,0>:b                  
        mad (8|M0)               r81.0<1>:f    acc1.0<1;0>:f     r17.0<1;0>:f      r108.0<1>:f     
        mov (8|M0)               r15.0<4>:ub   r97.1<4;1,0>:ub                  {F@7}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r25.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r55.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r21.0<1>:f      
        mov (8|M0)               r18.0<4>:ub   r23.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r57.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r17.0<4>:ub   r86.2<4;1,0>:ub                  {F@5}
        mov (8|M0)               r29.0<1>:f    r96.0<4;1,0>:b                  
        mov (8|M0)               r35.0<4>:ub   r86.1<4;1,0>:ub                 
        mul (8|M0)               r27.0<1>:f    r61.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       r50.0<1;0>:f      r100.0<1>:f      {Compacted}
        mov (8|M0)               r56.0<4>:ub   r23.2<4;1,0>:ub                 
        mad (8|M0)               r24.0<1>:f    r2.0<1;0>:f       r39.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    acc3.0<1;0>:f     r43.0<1;0>:f      r11.0<1>:f      
        mad (8|M0)               r20.0<1>:f    r81.0<1;0>:f      r91.0<1;0>:f      r107.0<1>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r14.0<1>:f      
        mad (8|M0)               r22.0<1>:f    acc0.0<1;0>:f     r32.0<1;0>:f      r101.0<1>:f     
        mov (8|M0)               r47.0<1>:f    r18.0<4;1,0>:b                   {I@4}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r33.0<1>:f    r65.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@7}
        mov (8|M0)               r34.0<1>:f    r17.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r32.0<1>:f    r15.0<4;1,0>:b                  
        mov (8|M0)               r102.0<1>:f   r35.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r7.0<4>:ub    r23.1<4;1,0>:ub                  {F@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r49.0<1;0>:f      r36.0<1>:f      
        mov (8|M0)               r3.0<1>:f     r56.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc3.0<1>:f   r24.0<1;0>:f      r38.0<1;0>:f      r30.0<1>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r27.0<1;0>:f      r60.0<1;0>:f      r46.0<1>:f       {Compacted}
        mul (8|M0)               r91.0<1>:f    r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               r96.0<1>:f    r28.0<1;0>:f      r42.0<1;0>:f      r29.0<1>:f       {Compacted}
        mov (8|M0)               r99.0<1>:f    r97.0<4;1,0>:b                  
        mad (8|M0)               r57.0<1>:f    r20.0<1;0>:f      r22.0<1;0>:f      r109.0<1>:f      {Compacted}
        mul (8|M0)               r2.0<1>:f     r75.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$0.dst}
        mad (8|M0)               r100.0<1>:f   r33.0<1;0>:f      r64.0<1;0>:f      r34.0<1>:f       {Compacted}
        mad (8|M0)               r98.0<1>:f    r31.0<1;0>:f      r53.0<1;0>:f      r32.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    acc1.0<1;0>:f     r48.0<1;0>:f      r4.0<1>:f       
        mov (8|M0)               r24.0<1>:f    r86.0<4;1,0>:b                  
        mad (8|M0)               r9.0<1>:f     r104.6<0;0>:f     acc3.0<1;0>:f     r106.0<1>:f      {Compacted}
        mov (8|M0)               r27.0<1>:f    r7.0<4;1,0>:b                    {I@1}
        mad (8|M0)               r15.0<1>:f    r81.0<1;0>:f      r59.0<1;0>:f      r8.0<1>:f        {Compacted}
        mad (8|M0)               r17.0<1>:f    r91.0<1;0>:f      r70.0<1;0>:f      r10.0<1>:f       {Compacted}
        mul (8|M0)               r28.0<1>:f    r80.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               r18.0<1>:f    r57.0<1;0>:f      r96.0<1;0>:f      r110.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r26.0<1>:f    r2.0<1;0>:f       r74.0<1;0>:f      r3.0<1>:f        {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r100.0<1;0>:f     r63.0<1;0>:f      r102.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r20.0<1>:f    r98.0<1;0>:f      r52.0<1;0>:f      r99.0<1>:f       {Compacted,F@7}
        mul (8|M0)               r41.0<1>:f    r85.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$5.dst}
        mov (8|M0)               r39.0<1>:f    r23.0<4;1,0>:b                  
        mad (8|M0)               r30.0<1>:f    r9.0<1;0>:f       r13.0<1;0>:f      r108.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r31.0<1>:f    r15.0<1;0>:f      r58.0<1;0>:f      r19.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r17.0<1;0>:f      r69.0<1;0>:f      r21.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   r28.0<1;0>:f      r79.0<1;0>:f      r25.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc2.0<1>:f   r26.0<1;0>:f      r73.0<1;0>:f      r27.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r36.0<1>:f    r22.0<1;0>:f      r62.0<1;0>:f      r24.0<1>:f       {Compacted,F@7}
        mad (8|M0)               acc3.0<1>:f   r18.0<1;0>:f      r20.0<1;0>:f      r112.0<1>:f      {Compacted,F@7}
        mul (8|M0)               r49.0<1>:f    r90.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r48.0<1>:f    r41.0<1;0>:f      r84.0<1;0>:f      r14.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r42.0<1>:f    r30.0<1;0>:f      r31.0<1;0>:f      r107.0<1>:f      {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    acc1.0<1;0>:f     r68.0<1;0>:f      r101.0<1>:f     
        mad (8|M0)               r46.0<1>:f    acc0.0<1;0>:f     r78.0<1;0>:f      r11.0<1>:f      
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r72.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               r44.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r111.0<1>:f      {F@7}
(W)     mov (8|M0)               r50.0<1>:ud   0x0:ud                             
        mul (8|M0)               r55.0<1>:f    r95.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               r54.0<1>:f    r49.0<1;0>:f      r89.0<1;0>:f      r34.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r53.0<1>:f    r48.0<1;0>:f      r83.0<1;0>:f      r32.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r51.0<1>:f    r42.0<1;0>:f      r43.0<1;0>:f      r109.0<1>:f      {Compacted,F@7}
        mad (8|M0)               acc1.0<1>:f   r46.0<1;0>:f      r77.0<1;0>:f      r29.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r50.0<1>:f    r44.0<1;0>:f      r45.0<1;0>:f      r113.0<1>:f      {Compacted,A@1}
        mad (8|M0)               acc0.0<1>:f   r55.0<1;0>:f      r94.0<1;0>:f      r3.0<1>:f        {Compacted,F@6}
        mad (8|M0)               acc2.0<1>:f   r54.0<1;0>:f      r88.0<1;0>:f      r102.0<1>:f      {Compacted,F@6}
        mad (8|M0)               acc3.0<1>:f   r53.0<1;0>:f      r82.0<1;0>:f      r99.0<1>:f       {Compacted,F@6}
        mad (8|M0)               acc1.0<1>:f   r51.0<1;0>:f      acc1.0<1;0>:f     r110.0<1>:f      {Compacted,F@6}
(W)     mov (4|M0)               r60.0<1>:ud   r50.4<1;1,0>:ud                  {F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r93.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r87.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc3.0<1;0>:f     r112.0<1>:f     
(W)     add (4|M0)               r64.0<1>:f    r50.0<1;1,0>:f    r60.0<1;1,0>:f   {I@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r39.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc2.0<1;0>:f     r111.0<1>:f     
(W)     add (1|M0)               r67.0<1>:f    r64.0<0;1,0>:f    r64.2<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r67.1<1>:f    r64.1<0;1,0>:f    r64.3<0;1,0>:f  
        mad (8|M0)               r115.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r113.0<1>:f     
(W)     add (1|M0)               r116.0<1>:f   r67.0<0;1,0>:f    r67.1<0;1,0>:f   {Compacted,F@2}
(~f1.1) goto (8|M0)                          L4360                  L4360                
L4328:
(W)     shl (1|M0)               r2.0<1>:d     r104.7<0;1,0>:d   6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r104.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r3      r116:1  0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4360:
        join (8|M0)                          L4624                                
L4376:
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r114.0<0;1,0>:ud  r5.6<0;1,0>:ud  
(~f0.1) goto (8|M0)                          L4560                  L4560                
L4408:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r115.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$6.src}
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r5.1<1>:f     r4.1<0;1,0>:f     r4.3<0;1,0>:f   
(W)     add (1|M0)               r117.0<1>:f   r5.0<0;1,0>:f     r5.1<0;1,0>:f    {Compacted,F@1}
(~f1.1) goto (8|M0)                          L4560                  L4560                
L4528:
(W)     shl (1|M0)               r2.0<1>:d     r114.0<0;1,0>:d   6:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r104.2<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@1}
(W)     send.slm (1|M0)          null     r3      r117:1  0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4560:
        join (8|M0)                          L4624                                
L4576:
(W)     add (1|M0)               r104.7<1>:d   r104.7<0;1,0>:d   2:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r104.7<0;1,0>:ud  r5.6<0;1,0>:ud   {I@1}
(f0.0)  goto.b (8|M0)                        L4624                  L1064                
L4624:
        join (8|M0)                          L4640                                
L4640:
        sync.nop                             null                             {Compacted,$0.dst}
(W)     send.slm (1|M0)          r2       r103    null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($5,$6)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r103.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$9.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r118.0<1>:d   r1.0<1;1,0>:uw                  
        shr (8|M0)               r119.0<1>:ud  r118.0<1;1,0>:ud  2:w               {I@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r119.0<1;1,0>:ud  r5.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7512                  L7512                
L4816:
        and (8|M0)               acc0.0<1>:d   r118.0<1;1,0>:d   3:w               {Compacted}
        shl (8|M0)               r12.0<1>:d    r119.0<1;1,0>:d   6:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     acc0.0<1;1,0>:d   2:w              
        and (8|M0)               r2.0<1>:d     r118.0<1;1,0>:d   0xFFFC:uw             
        or (8|M0)                r21.0<1>:d    r12.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:d     3:w                               {$10.src}
        send.slm (8|M0)          r27      r21     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r28.0<1>:d    r21.0<1;1,0>:d    16:w               {Compacted}
        or (8|M0)                r33.0<1>:d    r21.0<1;1,0>:d    32:w               {Compacted}
        send.slm (8|M0)          r32      r28     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r37      r33     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r5.8<0;1,0>:uw   {Compacted}
        bfn.0xEA (8|M0)          r4.0<1>:ud    r104.0<0;0>:ud    r118.0<1;0>:ud    r3.0<0>:ud       // s0|s1&s2
        mach (8|M0)              r7.0<1>:d     r2.0<1;1,0>:d     r5.4<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.4<1>:ud    r6.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    -1.442695e+00:f               {A@3}
        add (8|M0)               acc2.0<1>:d   r7.0<1;1,0>:d     r4.0<1;1,0>:d   
        or (8|M0)                r38.0<1>:d    r21.0<1;1,0>:d    48:w               {Compacted}
(W)     shl (1|M0)               r11.0<1>:d    r5.4<0;1,0>:d     1:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r43.0<1>:f    0xBF317200:f                              
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        add3 (8|M0)              r10.0<1>:d    r7.0<1;0>:d       r5.4<0;0>:d       r4.0<1>:d       
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    -1.442695e+00:f               {$12.dst}
        rndz (8|M0)              r42.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        shl (8|M0)               r8.0<1>:d     acc2.0<1;1,0>:d   2:w              
        send.slm (8|M0)          r41      r38     null:0  0x0            0x02100500           {A@6,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.ugm (8|M0)          r14      r2      null:0  a0.4        0x22302500           {ExBSO,A@3,$15} // wr:1+0, rd:3; load.ugm.d32x3.a32.bss[a0.4]
        send.ugm (8|M0)          r13      r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mul (1|M0)               r20.0<1>:d    r5.4<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               r46.0<1>:f    0xB5BFBE8E:f                              
        shl (8|M0)               r17.0<1>:d    r4.0<1;1,0>:d     2:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r5.4<0;1,0>:d     r4.0<1;1,0>:d   
        mul (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
        add3 (8|M0)              r19.0<1>:d    r7.0<1;0>:d       r11.0<0;0>:d      r4.0<1>:d       
        shl (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        rndz (8|M0)              r47.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r27.0<1;0>:f     r42.0<1;0>:f      r43.0<0>:f       {Compacted,F@4}
        send.ugm (8|M0)          r23      r17     null:0  a0.0        0x22100500           {ExBSO,A@4,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r22      r10     null:0  a0.2        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        shl (8|M0)               r26.0<1>:d    r118.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r24.0<1>:d    r11.0<0;1,0>:d    r4.0<1;1,0>:d    {Compacted}
        add3 (8|M0)              r25.0<1>:d    r7.0<1;0>:d       r20.0<0;0>:d      r4.0<1>:d       
        shl (8|M0)               r18.0<1>:d    acc2.0<1;1,0>:d   2:w              
        rndz (8|M0)              r51.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   -r32.0<1;0>:f     r47.0<1;0>:f      r43.0<0>:f       {Compacted,F@3}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r46.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r29      r18     null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r30      r19     null:0  a0.2        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r31.0<1>:d    r20.0<0;1,0>:d    r4.0<1;1,0>:d    {Compacted}
        or (8|M0)                r26.0<1>:d    r26.0<1;1,0>:d    12:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r25.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r37.0<1;0>:f     r51.0<1;0>:f      r43.0<0>:f       {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r46.0<0>:f       {Compacted}
        mul (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,I@3}
        send.ugm (8|M0)          r36      r26     null:0  a0.4        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.4]
        sync.nop                             null                             {Compacted,I@2}
        send.ugm (8|M0)          r34      r24     null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r35      r25     null:0  a0.2        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        math.exp (8|M0)          r56.0<1>:f    r42.0<1;1,0>:f                   {$8}
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    -1.442695e+00:f               {$14.dst}
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    2:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r51.0<1;0>:f      r46.0<0>:f       {Compacted}
        mul (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r57.0<1>:f    r49.0<1;1,0>:f                   {@4,$9}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r39      r31     null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        cmp (8|M0)    (gt)f1.1   null<1>:f     r27.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r60.0<1>:f    r47.0<1;1,0>:f                   {$11}
        rndz (8|M0)              r55.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r58.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r61.0<1>:f    r53.0<1;1,0>:f                   {@4,$12}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r27.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r32.0<1;1,0>:f    105.0:f              
        math.exp (8|M0)          r63.0<1>:f    r51.0<1;1,0>:f                   {$13}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc1.0<1>:f   -r41.0<1;0>:f     r55.0<1;0>:f      r43.0<0>:f       {Compacted,F@5}
        math.exp (8|M0)          r64.0<1>:f    r58.0<1;1,0>:f                   {@5,$14}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r37.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r60.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        add (8|M0)               r56.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r46.0<0>:f       {Compacted}
(f1.1)  mov (8|M0)               r56.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r32.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r63.0<1;1,0>:f    r64.0<1;1,0>:f   {Compacted,$13.dst}
        add (8|M0)               r60.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r62.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r67.0<1>:f    r56.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r60.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r37.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r65.0<1>:f    r55.0<1;1,0>:f                   {$8}
        add (8|M0)               r63.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r66.0<1>:f    r62.0<1;1,0>:f                   {@5,$9}
(~f1.1) sel (8|M0)               r68.0<1>:f    r60.0<1;1,0>:f    inf:f               {F@3}
(f0.0)  mov (8|M0)               r63.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.1   r69.0<1>:d    r67.0<1;1,0>:d    2139095040:d               {F@2}
(W)     mov (1|M0)               r73.0<1>:f    0x4F800000:f                               {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r41.0<1;1,0>:f    105.0:f              
(~f1.0) sel (8|M0)               r70.0<1>:f    r63.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.0   r71.0<1>:d    r68.0<1;1,0>:d    2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r66.0<1;1,0>:f   {Compacted,$8.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:f     r41.0<1;1,0>:f    -105.0:f              
(f1.1)  sel (8|M0)               r76.0<1>:f    r73.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r69.0<1;1,0>:ud   0x64000000:ud              {A@1}
        add (8|M0)               r65.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r72.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f0.1)  mov (8|M0)               r65.0<1>:f    1.0:f                              
(f1.1)  mov (8|M0)               r76.0<1>:f    0x2F800000:f                              
(~f0.0) sel (8|M0)               r74.0<1>:f    r65.0<1;1,0>:f    inf:f               {F@2}
(W)     mov (1|M0)               f1.1<1>:uw    r72.0<0;1,0>:uw                  {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r69.0<1;1,0>:d    0:w               {Compacted,F@1}
(W)     mov (1|M0)               r75.0<1>:hf   0x1:hf                             
        cmp (8|M0)    (eq)f1.0   null<1>:d     r71.0<1;1,0>:d    0:w              
(f1.1)  sel (8|M0)               r81.0<1>:f    r73.0<0;1,0>:f    1.0:f              
(f0.0)  sel (8|M0)               r77.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw              {F@2}
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r71.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   r78.0<1>:d    r70.0<1;1,0>:d    2139095040:d              
        and (8|M0)    (eq)f0.1   null<1>:d     r67.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r80.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r82.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   r83.0<1>:d    r74.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r81.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r78.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r79.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r68.0<1;1,0>:d    8388607:d              
(W)     mov (1|M0)               r84.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f1.0   null<1>:d     r70.0<1;1,0>:d    8388607:d              
(f0.0)  sel (8|M0)               r87.0<1>:f    r73.0<0;1,0>:f    1.0:f              
(f1.1)  mov (8|M0)               r87.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r84.0<0;1,0>:uw                  {A@1}
(f0.1)  sel (8|M0)               r85.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r90.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (eq)f0.1   null<1>:d     r78.0<1;1,0>:d    0:w              
        and (8|M0)    (eq)f1.0   null<1>:d     r74.0<1;1,0>:d    8388607:d              
(f1.1)  sel (8|M0)               r94.0<1>:f    r73.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r80.0<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r82.0<1;1,0>:uw   r85.0<1;1,0>:uw  {I@5}
(f0.1)  sel (8|M0)               r89.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r91.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r83.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r80.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r91.0<0;1,0>:uw                  {I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r77.0<1;1,0>:uw   r79.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f1.0   null<1>:d     r83.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r93.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  sel (8|M0)               r98.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r93.0<0;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r86.0<1>:f    r67.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r89.0<1;1,0>:uw   r90.0<1;1,0>:uw 
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r97.0<1>:uw   r75.0<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r92.0<1>:f    r68.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted,$1.dst}
        math.inv (8|M0)          r86.0<1>:f    r86.0<1;1,0>:f                   {@4,$11}
(f1.1)  mov (8|M0)               r94.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f1.0   null<1>:uw    r97.0<1;1,0>:uw   r98.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r80.0<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r99.0<1>:f    r70.0<1;1,0>:f    r87.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$3.dst}
        math.inv (8|M0)          r92.0<1>:f    r92.0<1;1,0>:f                   {$12}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r67.0<1;1,0>:f  
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r2.0<1>:f     r74.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted,$6.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r99.0<1>:f    r99.0<1;1,0>:f                   {@7,$13}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r68.0<1;1,0>:f   {I@3}
        mul (8|M0)               acc1.0<1>:f   r92.0<1;1,0>:f    acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r39.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r86.0<1>:f    acc0.0<1;1,0>:f   r76.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r2.0<1>:f     r2.0<1;1,0>:f                    {@6,$14}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r70.0<1;1,0>:f   {I@2}
(f0.0)  mov (8|M0)               r86.0<1>:f    1.0:f                              
        mul (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:f    acc2.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r92.0<1>:f    acc1.0<1;1,0>:f   r81.0<1;1,0>:f   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc3.0<1;1,0>:f   r74.0<1;1,0>:f   {I@1}
        add (8|M0)               acc1.0<1>:f   r86.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r92.0<1>:f    1.0:f                              
        mul (8|M0)               acc2.0<1>:f   r2.0<1;1,0>:f     acc3.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r99.0<1>:f    acc0.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted,F@3}
(f0.1)  mov (8|M0)               r99.0<1>:f    1.0:f                              
(W)     mul (8|M0)               acc0.0<1>:d   r119.0<1;1,0>:d   r5.8<0;1,0>:uw   {Compacted,A@2}
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r10.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted,F@2}
        mach (8|M0)              r12.0<1>:d    r119.0<1;1,0>:d   r5.4<0;1,0>:d    {Compacted}
(f1.0)  mov (8|M0)               r2.0<1>:f     1.0:f                              
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r12.0<1;1,0>:d    r4.0<1;1,0>:d    {I@2}
        add (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@1}
        shl (8|M0)               r12.0<1>:d    acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               r2.0<1>:f     acc2.0<1;1,0>:f   0.25:f               {Compacted}
        send.ugm (8|M0)          null     r12     r2:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7512:
        join (8|M0)                          L7528                                
L7528:
(W)     mov (8|M0)               r127.0<1>:f   r103.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7552:
(W)     mov (16|M0)              null<1>:ud    0xA3E69D2B:ud                             
(W)     mov (16|M0)              null<1>:ud    0xE25CF5BE:ud                             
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
