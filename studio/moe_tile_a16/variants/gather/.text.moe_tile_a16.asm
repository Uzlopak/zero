// Variant gather: an ocloc disasm of a throwaway .cl (not hand-edited). Each lane loads its two source words
// straight from memory (lane/2 and lane/2+4 of the block read) instead of two variable shuffles per output word.
// Same stores and scales, so the bytes match the shipped kernel; no indirect register addressing, no scratch.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r28.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r29.0<1>:d    r28.1<0;1,0>:d                   {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.6<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r29.2<1>:d    r29.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r29.1<1>:d    r28.6<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    r29.2<0;1,0>:d                   {I@2}
(W)     shl (1|M0)               r29.4<1>:d    r29.1<0;1,0>:d    3:w               {I@2}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     mov (1|M0)               r29.3<1>:d    r4.0<0;1,0>:d                    {$1.dst}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r29.4<0;1,0>:ud   r29.3<0;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L5680                  L5680                
L256:
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r2.4<0;1,0>:d     0:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
        mov (8|M0)               r30.0<1>:d    r4.0<1;1,0>:w                    {I@1}
(~f1.0) goto (8|M0)                          L352                  L352                
L320:
        mov (8|M0)               r31.0<1>:d    -1:w                              
        goto (8|M0)                          L352                  L808                
L352:
        join (8|M0)                          L808                                
L368:
        add (8|M0)               r4.0<1>:d     r29.4<0;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@5}
(W)     add (1|M0)               r2.1<1>:d     r29.3<0;1,0>:d    -1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r29.0<0;1,0>:d    r2.6<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r29.0<0;1,0>:d    r2.3<0;1,0>:d    {Compacted}
        sel (8|M0)    (lt)f0.0   r5.0<1>:ud    r4.0<1;1,0>:ud    r2.1<0;1,0>:ud   {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r2.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.0<1;1,0>:d    {I@2}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:f     r2.4<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r7.1<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.1<1>:f     r8.0<0;1,0>:f                    {@2,$3}
        mov (8|M0)               r9.0<1>:f     r6.0<1;1,0>:ud                   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r4.0<1>:f     r8.1<0;0>:f       r7.1<0;0>:f       r8.1<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r8.0<0;1,0>:f                   
        mov (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:f                    {F@2}
        mul (8|M0)               r10.0<1>:f    r9.0<1;1,0>:f     r4.0<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r2.4<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
        add (8|M0)               r11.0<1>:d    r6.0<1;1,0>:d     -r11.0<1;1,0>:d  {Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   r10.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r4.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (8|M0)               r5.0<1>:f     r11.0<1;1,0>:ud                  {Compacted,I@2}
        mov (8|M0)               r15.0<1>:f    r14.0<1;1,0>:ud                  {Compacted,I@1}
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       r15.0<1;0>:f      -r8.0<0>:f       {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   r5.0<1;0>:f       r15.0<1;0>:f      -r4.1<0>:f       {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r17.0<1>:f    r4.0<0;1,0>:f     acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (8|M0)               r18.0<1>:ud   r17.0<1;1,0>:f                   {A@1}
        add (8|M0)               r19.0<1>:d    r18.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r19.0<1;1,0>:d    r2.8<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r19.0<1>:d    r19.0<1;1,0>:d    r2.4<0;1,0>:d    {Compacted}
        add (8|M0)               r19.0<1>:d    r6.0<1;1,0>:d     -r19.0<1;1,0>:d  {Compacted,I@1}
        cmp (8|M0)    (ge)f1.0   r20.0<1>:ud   r19.0<1;1,0>:ud   r2.4<0;1,0>:ud   {I@1}
        add3 (8|M0)              r31.0<1>:d    r18.0<1;0>:d      r14.0<1;0>:d      -r20.0<1>:d      {I@1}
L808:
        join (8|M0)                          L5680                                
L824:
(W)     shr (1|M0)               r29.5<1>:ud   r2.2<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r29.6<1>:d    r28.8<0;1,0>:ub                 
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r29.5<0;1,0>:ud   r29.6<0;1,0>:ud  {I@1}
(~f0.1) goto (8|M0)                          L5680                  L5680                
L888:
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    r29.2<0;1,0>:d                  
        shr (8|M0)               r14.0<1>:ud   r31.0<1;1,0>:ud   3:w              
        shl (8|M0)               r8.0<1>:d     r31.0<1;1,0>:d    3:w               {Compacted}
(W)     send.ugm (1|M0)          r4       r2      null:0  a0.0        0x22108500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     56:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r30.0<1;1,0>:ud   1:w              
        shl (8|M0)               r36.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r29.5<0;1,0>:d    9:w               {Compacted,$4.src}
        and (8|M0)    (eq)f0.1   null<1>:d     r30.0<1;1,0>:d    1:w              
        or (8|M0)                r36.0<1>:d    r2.0<0;1,0>:d     r36.0<1;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r3.2<1>:ud    r4.0<0;1,0>:ud    3:w               {$4.dst}
(W)     add (1|M0)               r5.0<1>:d     r3.2<0;1,0>:d     r29.1<0;1,0>:d   {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r29.10<0;1,0>:uw {Compacted,I@1}
(W)     mach (1|M0)              r6.0<1>:d     r5.0<0;1,0>:d     r29.5<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.3<0;1,0>:d     r29.10<0;1,0>:uw
(W)     mach (1|M0)              r7.0<1>:d     r2.3<0;1,0>:d     r29.5<0;1,0>:d  
(W)     mul (8|M0)               acc0.0<1>:d   r14.0<1;1,0>:d    r29.10<0;1,0>:uw {Compacted}
        mach (8|M0)              r14.0<1>:d    r14.0<1;1,0>:d    r29.5<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               r34.0<1>:d    r6.0<0;1,0>:d     544:w               {Compacted,I@5}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    7:w               {Compacted,I@2}
        add3 (8|M0)              r4.0<1>:d     r7.0<0;0>:d       r14.0<1;0>:d      r8.0<1>:d        {I@1}
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     r4.1<0;1,0>:d   
        add (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     r4.2<0;1,0>:d    {Compacted}
        add (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     r4.3<0;1,0>:d    {Compacted}
        add (8|M0)               r12.0<1>:d    r9.0<1;1,0>:d     r4.4<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     r4.5<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r9.0<1;1,0>:d     r4.6<0;1,0>:d    {Compacted}
        shl (8|M0)               r35.0<1>:d    acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r9.0<1;1,0>:d     r4.7<0;1,0>:d   
        shl (8|M0)               r38.0<1>:d    acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r39.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r42.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r43.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r46.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@7}
        shl (8|M0)               r47.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@7}
        shl (8|M0)               r50.0<1>:d    acc0.0<1;1,0>:d   2:w              
L1328:
(W)     shl (1|M0)               r29.7<1>:d    r29.6<0;1,0>:d    9:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r6.0<1>:d     r35.0<1;0>:d      r29.7<0;0>:d      256:w               {I@2}
        add3 (8|M0)              r7.0<1>:d     r35.0<1;0>:d      r29.7<0;0>:d      272:w              
        add (8|M0)               r4.0<1>:d     r35.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted,$7.src}
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r13      r7      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add3 (8|M0)              r5.0<1>:d     r35.0<1;0>:d      r29.7<0;0>:d      16:w              
        send.ugm (8|M0)          r10      r4      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r5      null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               r8.0<1>:d     r38.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        add3 (8|M0)              r9.0<1>:d     r38.0<1;0>:d      r29.7<0;0>:d      16:w               {$5.src}
        add3 (8|M0)              r16.0<1>:d    r38.0<1;0>:d      r29.7<0;0>:d      256:w              
        add3 (8|M0)              r17.0<1>:d    r38.0<1;0>:d      r29.7<0;0>:d      272:w              
        send.ugm (8|M0)          r14      r8      null:0  a0.0        0x22100500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r9      null:0  a0.0        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r16     null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r19      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r29.6<0;1,0>:d    r2.6<0;1,0>:uw  
(W)     mach (1|M0)              r2.0<1>:d     r29.6<0;1,0>:d    r2.3<0;1,0>:d   
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r5.0<1>:w     r12.2<4;1,0>:b                   {$8.dst}
        mov (8|M0)               r7.0<1>:w     r12.3<4;1,0>:b                   {$9.src}
        mov (8|M0)               r6.0<1>:w     r13.2<4;1,0>:b                   {$9.dst}
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b                   {$12.src}
(f0.1)  sel (8|M0)               r25.0<4>:b    r12.0<4;1,0>:b    r5.0<1;1,0>:w    {I@4}
(f0.1)  sel (8|M0)               r25.1<4>:b    r13.0<4;1,0>:b    r6.0<1;1,0>:w    {I@3}
(f0.1)  sel (8|M0)               r25.2<4>:b    r12.1<4;1,0>:b    r7.0<1;1,0>:w   
        add3 (8|M0)              r6.0<1>:d     r39.0<1;0>:d      r29.7<0;0>:d      256:w              
        add3 (8|M0)              r7.0<1>:d     r39.0<1;0>:d      r29.7<0;0>:d      272:w              
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r25.3<4>:b    r13.1<4;1,0>:b    r8.0<1;1,0>:w   
        send.ugm (8|M0)          r13      r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r20.0<1>:w    r10.2<4;1,0>:b                   {$10.dst}
        mov (8|M0)               r22.0<1>:w    r10.3<4;1,0>:b                  
        mov (8|M0)               r21.0<1>:w    r11.2<4;1,0>:b                   {$11.dst}
        mov (8|M0)               r4.0<1>:w     r11.3<4;1,0>:b                  
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r9.0<1>:w     r14.2<4;1,0>:b                   {$12.dst}
        mov (8|M0)               r24.0<1>:w    r14.3<4;1,0>:b                  
        mov (8|M0)               r23.0<1>:w    r15.2<4;1,0>:b                   {$13.dst}
        mov (8|M0)               r16.0<1>:w    r15.3<4;1,0>:b                   {$14.src}
        add (8|M0)               r8.0<1>:d     r42.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$15.src}
(f0.1)  sel (8|M0)               r17.0<4>:b    r10.0<4;1,0>:b    r20.0<1;1,0>:w   {I@7}
(f0.1)  sel (8|M0)               r17.1<4>:b    r11.0<4;1,0>:b    r21.0<1;1,0>:w   {I@7}
(f0.1)  sel (8|M0)               r17.2<4>:b    r10.1<4;1,0>:b    r22.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r17.3<4>:b    r11.1<4;1,0>:b    r4.0<1;1,0>:w    {I@7}
        add3 (8|M0)              r5.0<1>:d     r39.0<1;0>:d      r29.7<0;0>:d      16:w              
(f0.1)  sel (8|M0)               r26.0<4>:b    r14.0<4;1,0>:b    r9.0<1;1,0>:w    {I@7}
        add (8|M0)               r4.0<1>:d     r39.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        mov (8|M0)               r51.0<1>:f    r17.0<1;1,0>:f                   {Compacted,A@4}
(f0.1)  sel (8|M0)               r26.1<4>:b    r15.0<4;1,0>:b    r23.0<1;1,0>:w  
        add3 (8|M0)              r9.0<1>:d     r42.0<1;0>:d      r29.7<0;0>:d      16:w              
        add3 (8|M0)              r17.0<1>:d    r42.0<1;0>:d      r29.7<0;0>:d      272:w               {F@1}
(f0.1)  sel (8|M0)               r26.2<4>:b    r14.1<4;1,0>:b    r24.0<1;1,0>:w  
        send.ugm (8|M0)          r14      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r26.3<4>:b    r15.1<4;1,0>:b    r16.0<1;1,0>:w  
        add3 (8|M0)              r16.0<1>:d    r42.0<1;0>:d      r29.7<0;0>:d      256:w              
        send.ugm (8|M0)          r11      r5      null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r4      null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r9      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r32.0<1>:b    r18.0<4;1,0>:b                   {$14.dst}
        mov (8|M0)               r33.0<1>:b    r18.1<4;1,0>:b                  
        mov (8|M0)               r37.0<1>:b    r18.2<4;1,0>:b                  
        mov (8|M0)               r40.0<1>:b    r18.3<4;1,0>:b                  
        send.ugm (8|M0)          r18      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r41.0<1>:b    r19.0<4;1,0>:b                   {$15.dst}
        mov (8|M0)               r44.0<1>:b    r19.1<4;1,0>:b                  
        mov (8|M0)               r45.0<1>:b    r19.2<4;1,0>:b                  
        mov (8|M0)               r48.0<1>:b    r19.3<4;1,0>:b                  
        send.ugm (8|M0)          r19      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
        mov (8|M0)               r52.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
(~f0.1) mov (8|M0)               r49.0<1>:b    r37.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r67.0<1>:b    r40.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r68.0<1>:b    r45.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r69.0<1>:b    r48.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r49.0<1>:b    r32.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r67.0<1>:b    r33.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r68.0<1>:b    r41.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r69.0<1>:b    r44.0<1;1,0>:b                  
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r5.0<1>:w     r12.2<4;1,0>:b                   {$0.dst}
        mov (8|M0)               r7.0<1>:w     r12.3<4;1,0>:b                   {$1.src}
        mov (8|M0)               r6.0<1>:w     r13.2<4;1,0>:b                   {$1.dst}
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b                   {$2.src}
(f0.1)  sel (8|M0)               r26.0<4>:b    r12.0<4;1,0>:b    r5.0<1;1,0>:w    {A@1}
(f0.1)  sel (8|M0)               r26.1<4>:b    r13.0<4;1,0>:b    r6.0<1;1,0>:w    {I@3}
(f0.1)  sel (8|M0)               r26.2<4>:b    r12.1<4;1,0>:b    r7.0<1;1,0>:w   
        add3 (8|M0)              r6.0<1>:d     r43.0<1;0>:d      r29.7<0;0>:d      256:w              
        add3 (8|M0)              r7.0<1>:d     r43.0<1;0>:d      r29.7<0;0>:d      272:w              
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r26.3<4>:b    r13.1<4;1,0>:b    r8.0<1;1,0>:w   
        send.ugm (8|M0)          r13      r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r17.0<4>:b    r49.0<1;1,0>:b                   {$10.src}
        add (8|M0)               r8.0<1>:d     r46.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        mov (8|M0)               r17.1<4>:b    r68.0<1;1,0>:b                  
        mov (8|M0)               r17.2<4>:b    r67.0<1;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r69.0<1;1,0>:b                  
        mov (8|M0)               r59.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r5.0<1>:d     r43.0<1;0>:d      r29.7<0;0>:d      16:w              
        mov (8|M0)               r60.0<1>:f    r17.0<1;1,0>:f                   {Compacted,A@2}
        add3 (8|M0)              r17.0<1>:d    r46.0<1;0>:d      r29.7<0;0>:d      272:w               {F@1}
        mov (8|M0)               r61.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r9.0<1>:w     r14.2<4;1,0>:b                   {$2.dst}
        mov (8|M0)               r24.0<1>:w    r14.3<4;1,0>:b                  
(f0.1)  sel (8|M0)               r27.0<4>:b    r14.0<4;1,0>:b    r9.0<1;1,0>:w    {I@2}
        mov (8|M0)               r21.0<1>:w    r11.2<4;1,0>:b                   {$3.dst}
        mov (8|M0)               r4.0<1>:w     r11.3<4;1,0>:b                   {$4.src}
        add3 (8|M0)              r9.0<1>:d     r46.0<1;0>:d      r29.7<0;0>:d      16:w              
        mov (8|M0)               r20.0<1>:w    r10.2<4;1,0>:b                   {$4.dst}
        mov (8|M0)               r22.0<1>:w    r10.3<4;1,0>:b                  
        mov (8|M0)               r23.0<1>:w    r15.2<4;1,0>:b                   {$8.dst}
        mov (8|M0)               r16.0<1>:w    r15.3<4;1,0>:b                   {$9.src}
(f0.1)  sel (8|M0)               r25.0<4>:b    r10.0<4;1,0>:b    r20.0<1;1,0>:w   {I@4}
(f0.1)  sel (8|M0)               r27.1<4>:b    r15.0<4;1,0>:b    r23.0<1;1,0>:w   {I@3}
(f0.1)  sel (8|M0)               r25.1<4>:b    r11.0<4;1,0>:b    r21.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r27.2<4>:b    r14.1<4;1,0>:b    r24.0<1;1,0>:w  
        send.ugm (8|M0)          r14      r8      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r25.2<4>:b    r10.1<4;1,0>:b    r22.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r27.3<4>:b    r15.1<4;1,0>:b    r16.0<1;1,0>:w  
        send.ugm (8|M0)          r15      r9      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r25.3<4>:b    r11.1<4;1,0>:b    r4.0<1;1,0>:w   
        add3 (8|M0)              r16.0<1>:d    r46.0<1;0>:d      r29.7<0;0>:d      256:w              
        add (8|M0)               r4.0<1>:d     r43.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r11      r5      null:0  a0.0        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r70.0<1>:b    r18.0<4;1,0>:b                   {$9.dst}
        mov (8|M0)               r71.0<1>:b    r18.1<4;1,0>:b                  
        mov (8|M0)               r72.0<1>:b    r18.2<4;1,0>:b                  
        mov (8|M0)               r73.0<1>:b    r18.3<4;1,0>:b                  
        send.ugm (8|M0)          r18      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r74.0<1>:b    r19.0<4;1,0>:b                   {$10.dst}
        mov (8|M0)               r75.0<1>:b    r19.1<4;1,0>:b                  
        mov (8|M0)               r76.0<1>:b    r19.2<4;1,0>:b                  
        mov (8|M0)               r77.0<1>:b    r19.3<4;1,0>:b                  
        send.ugm (8|M0)          r19      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(~f0.1) mov (8|M0)               r78.0<1>:b    r72.0<1;1,0>:b                  
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r5.0<1>:w     r12.2<4;1,0>:b                   {$11.dst}
        mov (8|M0)               r7.0<1>:w     r12.3<4;1,0>:b                   {$12.src}
        mov (8|M0)               r6.0<1>:w     r13.2<4;1,0>:b                   {$12.dst}
(f0.1)  sel (8|M0)               r26.0<4>:b    r12.0<4;1,0>:b    r5.0<1;1,0>:w    {A@1}
(f0.1)  sel (8|M0)               r26.1<4>:b    r13.0<4;1,0>:b    r6.0<1;1,0>:w    {I@2}
        add3 (8|M0)              r6.0<1>:d     r47.0<1;0>:d      r29.7<0;0>:d      256:w              
(f0.1)  sel (8|M0)               r26.2<4>:b    r12.1<4;1,0>:b    r7.0<1;1,0>:w   
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b                   {$13.src}
        add3 (8|M0)              r7.0<1>:d     r47.0<1;0>:d      r29.7<0;0>:d      272:w              
(f0.1)  sel (8|M0)               r26.3<4>:b    r13.1<4;1,0>:b    r8.0<1;1,0>:w    {I@2}
        send.ugm (8|M0)          r13      r7      null:0  a0.0        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(~f0.1) mov (8|M0)               r79.0<1>:b    r73.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r80.0<1>:b    r76.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r81.0<1>:b    r77.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r78.0<1>:b    r70.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r79.0<1>:b    r71.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r80.0<1>:b    r74.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r81.0<1>:b    r75.0<1;1,0>:b                  
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r17.0<4>:b    r78.0<1;1,0>:b                   {I@4}
        mov (8|M0)               r17.1<4>:b    r80.0<1;1,0>:b                   {I@3}
        mov (8|M0)               r17.2<4>:b    r79.0<1;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r81.0<1;1,0>:b                   {I@4}
        mov (8|M0)               r54.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r62.0<1>:f    r17.0<1;1,0>:f                   {Compacted,A@1}
        add3 (8|M0)              r17.0<1>:d    r50.0<1;0>:d      r29.7<0;0>:d      272:w               {F@1}
        mov (8|M0)               r53.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r5.0<1>:d     r47.0<1;0>:d      r29.7<0;0>:d      16:w              
        add (8|M0)               r8.0<1>:d     r50.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r9.0<1>:w     r14.2<4;1,0>:b                   {$13.dst}
        mov (8|M0)               r24.0<1>:w    r14.3<4;1,0>:b                  
(f0.1)  sel (8|M0)               r27.0<4>:b    r14.0<4;1,0>:b    r9.0<1;1,0>:w    {I@2}
        mov (8|M0)               r23.0<1>:w    r15.2<4;1,0>:b                   {$14.dst}
        mov (8|M0)               r16.0<1>:w    r15.3<4;1,0>:b                   {$1.src}
(f0.1)  sel (8|M0)               r27.1<4>:b    r15.0<4;1,0>:b    r23.0<1;1,0>:w   {I@2}
(f0.1)  sel (8|M0)               r27.2<4>:b    r14.1<4;1,0>:b    r24.0<1;1,0>:w  
        mov (8|M0)               r21.0<1>:w    r11.2<4;1,0>:b                   {$15.dst}
        mov (8|M0)               r4.0<1>:w     r11.3<4;1,0>:b                   {$0.src}
(f0.1)  sel (8|M0)               r27.3<4>:b    r15.1<4;1,0>:b    r16.0<1;1,0>:w   {I@5}
        mov (8|M0)               r20.0<1>:w    r10.2<4;1,0>:b                   {$0.dst}
        mov (8|M0)               r22.0<1>:w    r10.3<4;1,0>:b                  
        add3 (8|M0)              r16.0<1>:d    r50.0<1;0>:d      r29.7<0;0>:d      256:w              
        add3 (8|M0)              r9.0<1>:d     r50.0<1;0>:d      r29.7<0;0>:d      16:w              
(f0.1)  sel (8|M0)               r25.0<4>:b    r10.0<4;1,0>:b    r20.0<1;1,0>:w   {A@1}
        mov (8|M0)               r82.0<1>:b    r18.0<4;1,0>:b                   {$1.dst}
        mov (8|M0)               r83.0<1>:b    r18.1<4;1,0>:b                  
        mov (8|M0)               r84.0<1>:b    r18.2<4;1,0>:b                  
        mov (8|M0)               r85.0<1>:b    r18.3<4;1,0>:b                  
        send.ugm (8|M0)          r18      r16     null:0  a0.0        0x22100500           {ExBSO,A@1,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r25.1<4>:b    r11.0<4;1,0>:b    r21.0<1;1,0>:w  
        mov (8|M0)               r86.0<1>:b    r19.0<4;1,0>:b                   {$2.dst}
        mov (8|M0)               r87.0<1>:b    r19.1<4;1,0>:b                  
        mov (8|M0)               r88.0<1>:b    r19.2<4;1,0>:b                  
        mov (8|M0)               r89.0<1>:b    r19.3<4;1,0>:b                  
        send.ugm (8|M0)          r19      r17     null:0  a0.0        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r25.2<4>:b    r10.1<4;1,0>:b    r22.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r25.3<4>:b    r11.1<4;1,0>:b    r4.0<1;1,0>:w   
        add (8|M0)               r4.0<1>:d     r47.0<1;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r14      r8      null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r15      r9      null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r11      r5      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          r10      r4      null:0  a0.0        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r5.0<1>:w     r12.2<4;1,0>:b                   {$3.dst}
        mov (8|M0)               r63.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.5<0;1,0>:d                    {A@1}
(f0.1)  sel (8|M0)               r26.0<4>:b    r12.0<4;1,0>:b    r5.0<1;1,0>:w    {A@1}
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r31.0<1;1,0>:d  
        mov (8|M0)               r6.0<1>:w     r13.2<4;1,0>:b                   {$4.dst}
        shl (8|M0)               r5.0<1>:d     acc0.0<1;1,0>:d   2:w              
(f0.1)  sel (8|M0)               r26.1<4>:b    r13.0<4;1,0>:b    r6.0<1;1,0>:w    {I@2}
        send.ugm (8|M0)          r6       r5      null:0  a0.0        0x22100500           {ExBSO,A@1,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        mov (8|M0)               r7.0<1>:w     r12.3<4;1,0>:b                  
        mov (8|M0)               r8.0<1>:w     r13.3<4;1,0>:b                   {$10.src}
(~f0.1) mov (8|M0)               r90.0<1>:b    r84.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r91.0<1>:b    r85.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r92.0<1>:b    r88.0<1;1,0>:b                  
(~f0.1) mov (8|M0)               r93.0<1>:b    r89.0<1;1,0>:b                  
(f0.1)  sel (8|M0)               r26.2<4>:b    r12.1<4;1,0>:b    r7.0<1;1,0>:w    {I@6}
(f0.1)  mov (8|M0)               r90.0<1>:b    r82.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r91.0<1>:b    r83.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r92.0<1>:b    r86.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r93.0<1>:b    r87.0<1;1,0>:b                  
(f0.1)  sel (8|M0)               r26.3<4>:b    r13.1<4;1,0>:b    r8.0<1;1,0>:w    {I@7}
(W)     shl (1|M0)               r8.0<1>:d     r29.6<0;1,0>:d    5:w               {Compacted}
(W)     add (1|M0)               r29.6<1>:d    r29.6<0;1,0>:d    8:w              
        mov (8|M0)               r56.0<1>:f    r27.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r55.0<1>:f    r25.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r17.0<4>:b    r90.0<1;1,0>:b                   {I@7}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r29.6<0;1,0>:ud   r29.5<0;1,0>:ud  {I@3}
        mov (8|M0)               r17.1<4>:b    r92.0<1;1,0>:b                  
        mov (8|M0)               r17.2<4>:b    r91.0<1;1,0>:b                  
        mov (8|M0)               r17.3<4>:b    r93.0<1;1,0>:b                  
        mov (8|M0)               r65.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r7.0<1>:d     r8.0<0;0>:d       r36.0<1;0>:d      r34.0<0>:d      
        mov (8|M0)               r64.0<1>:f    r17.0<1;1,0>:f                   {Compacted,A@2}
        mov (8|M0)               r94.0<1>:b    r18.0<4;1,0>:b                   {$8.dst}
        mov (8|M0)               r95.0<1>:b    r18.1<4;1,0>:b                  
        mov (8|M0)               r96.0<1>:b    r18.2<4;1,0>:b                  
        mov (8|M0)               r97.0<1>:b    r18.3<4;1,0>:b                  
(~f0.1) mov (8|M0)               r102.0<1>:b   r96.0<1;1,0>:b                   {I@2}
(~f0.1) mov (8|M0)               r103.0<1>:b   r97.0<1;1,0>:b                   {I@2}
        mov (8|M0)               r98.0<1>:b    r19.0<4;1,0>:b                   {$9.dst}
        mov (8|M0)               r99.0<1>:b    r19.1<4;1,0>:b                  
        mov (8|M0)               r100.0<1>:b   r19.2<4;1,0>:b                  
        mov (8|M0)               r101.0<1>:b   r19.3<4;1,0>:b                  
(f0.1)  mov (8|M0)               r102.0<1>:b   r94.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r103.0<1>:b   r95.0<1;1,0>:b                  
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r9.0<1>:w     r14.2<4;1,0>:b                   {$10.dst}
        mov (8|M0)               r24.0<1>:w    r14.3<4;1,0>:b                  
(~f0.1) mov (8|M0)               r104.0<1>:b   r100.0<1;1,0>:b                  {I@6}
        mov (8|M0)               r23.0<1>:w    r15.2<4;1,0>:b                   {$11.dst}
        mov (8|M0)               r16.0<1>:w    r15.3<4;1,0>:b                  
(~f0.1) mov (8|M0)               r105.0<1>:b   r101.0<1;1,0>:b                  {I@7}
        mov (8|M0)               r21.0<1>:w    r11.2<4;1,0>:b                   {$12.dst}
        mov (8|M0)               r4.0<1>:w     r11.3<4;1,0>:b                   {$13.src}
        mov (8|M0)               r20.0<1>:w    r10.2<4;1,0>:b                   {$13.dst}
        mov (8|M0)               r22.0<1>:w    r10.3<4;1,0>:b                  
(f0.1)  mov (8|M0)               r104.0<1>:b   r98.0<1;1,0>:b                  
(f0.1)  mov (8|M0)               r105.0<1>:b   r99.0<1;1,0>:b                  
(f0.1)  sel (8|M0)               r27.0<4>:b    r14.0<4;1,0>:b    r9.0<1;1,0>:w    {F@4}
(f0.1)  sel (8|M0)               r25.0<4>:b    r10.0<4;1,0>:b    r20.0<1;1,0>:w   {A@3}
(f0.1)  sel (8|M0)               r27.1<4>:b    r15.0<4;1,0>:b    r23.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r25.1<4>:b    r11.0<4;1,0>:b    r21.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r27.2<4>:b    r14.1<4;1,0>:b    r24.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r25.2<4>:b    r10.1<4;1,0>:b    r22.0<1;1,0>:w   {I@7}
(f0.1)  sel (8|M0)               r27.3<4>:b    r15.1<4;1,0>:b    r16.0<1;1,0>:w  
(f0.1)  sel (8|M0)               r25.3<4>:b    r11.1<4;1,0>:b    r4.0<1;1,0>:w   
        mov (8|M0)               r4.0<4>:b     r102.0<1;1,0>:b                 
        mov (8|M0)               r4.1<4>:b     r104.0<1;1,0>:b                  {I@7}
        mov (8|M0)               r4.2<4>:b     r103.0<1;1,0>:b                 
        mov (8|M0)               r4.3<4>:b     r105.0<1;1,0>:b                 
(W)     add (1|M0)               r9.0<1>:d     r34.0<0;1,0>:d    r29.7<0;1,0>:d   {Compacted}
        mov (8|M0)               r58.0<1>:f    r27.0<1;1,0>:f                   {Compacted,I@7}
        mov (8|M0)               r57.0<1>:f    r25.0<1;1,0>:f                   {Compacted,I@6}
        mov (8|M0)               r66.0<1>:f    r4.0<1;1,0>:f                    {Compacted,A@2}
(W)     add3 (1|M0)              r4.0<1>:d     r34.0<0;0>:d      r29.7<0;0>:d      256:w               {F@1}
        sync.nop                             null                             {Compacted,$14.dst}
        send.ugm (8|M0)          null     r7      r6:1    a0.0        0x22000504           {ExBSO,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          null     r9      r51:8   a0.0        0x2200E704           {ExBSO,$5} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r4      r59:8   a0.0        0x2200E704           {ExBSO,A@1,$7} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(f0.0)  goto.b (8|M0)                        L5680                  L1328                
L5680:
        join (8|M0)                          L5696                                
L5696:
(W)     mov (8|M0)               r127.0<1>:f   r28.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5720:
(W)     mov (16|M0)              null<1>:ud    0xEE4D445A:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB55EB9CC:ud                             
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
