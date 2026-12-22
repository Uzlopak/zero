// attn_merge, simd8: logical subgroup 8, lane l takes segments l, l+8, l+16, l+24. Compiled from a throwaway .cl with ocloc arl-h, not hand-edited.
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
(W)     mov (8|M0)               r41.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r41.6<0;1,0>:ud   r3.0<0;1,0>:ud   {$1.dst}
(~f0.1) goto (8|M0)                          L4768                  L4768                
L384:
(W)     mul (1|M0)               acc0.0<1>:d   r41.6<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r2.0<1>:d     r41.6<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r44.0<1>:d    r2.0<0;1,0>:d     r41.1<0;1,0>:d   {Compacted,I@2}
(W)     add (1|M0)               r3.4<1>:d     r5.2<0;1,0>:d     -1:w              
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:w     8:w               {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r44.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@3}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r3.0<1;1,0>:w     r3.4<0;1,0>:ud   {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r44.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:w     16:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r4.0<1;1,0>:ud    r3.4<0;1,0>:ud   {Compacted,I@5}
(W)     add (1|M0)               r3.5<1>:d     r5.1<0;1,0>:d     2:w              
        add (8|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@4}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:w     24:w              
        sel (8|M0)    (lt)f0.0   r2.0<1>:ud    r9.0<1;1,0>:ud    r3.4<0;1,0>:ud   {Compacted,I@5}
        add (8|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@5}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@4}
        sel (8|M0)    (lt)f0.0   r11.0<1>:ud   r10.0<1;1,0>:ud   r3.4<0;1,0>:ud   {Compacted,I@4}
        add (8|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@4}
        mach (8|M0)              r7.0<1>:d     r7.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@5}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
        add (8|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@5}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        shl (8|M0)               r45.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted,I@6}
        shl (8|M0)               r47.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@5}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r3.10<0;1,0>:uw  {Compacted,I@7}
        shl (8|M0)               r49.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@4}
        mach (8|M0)              r11.0<1>:d    r11.0<1;1,0>:d    r3.5<0;1,0>:d    {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r12      r7      null:0  a0.0        0x22201500           {ExBSO,A@4,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r16      r8      null:0  a0.0        0x22201500           {ExBSO,A@3,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        shl (8|M0)               r51.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r20      r2      null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@1}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.2<0;1,0>:ud    r3.0<1;1,0>:w   
        send.ugm (8|M0)          r24      r11     null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    r5.2<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    r5.2<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r5.2<0;1,0>:ud  
(W)     mov (8|M0)               r2.0<1>:f     -inf:f                               {Compacted,$5.src}
(W)     mov (1|M0)               r44.1<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:d    r1.0<1;1,0>:uw                  
(f0.1)  sel (8|M0)               acc0.0<1>:f   r12.0<1;1,0>:f    -inf:f               {$3.dst}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:f    -inf:f               {$4.dst}
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r55.0<1;1,0>:ud  {A@1}
        sel (8|M0)    (ge)f0.0   acc2.0<1>:f   acc0.0<1;1,0>:f   acc1.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc3.0<1>:f   r20.0<1;1,0>:f    -inf:f               {$5.dst}
        cmp (8|M0)    (ne)f1.0   r48.0<1>:f    acc1.0<1;1,0>:f   -inf:f              
        sel (8|M0)    (ge)f0.0   r18.0<1>:f    acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
(f1.1)  sel (8|M0)               acc2.0<1>:f   r24.0<1;1,0>:f    -inf:f               {$6.dst}
        cmp (8|M0)    (ne)f0.1   r50.0<1>:f    acc3.0<1;1,0>:f   -inf:f              
        sel (8|M0)    (ge)f0.0   r2.0<1>:f     r18.0<1;1,0>:f    acc2.0<1;1,0>:f  {F@3}
        cmp (8|M0)    (ne)f1.1   r46.0<1>:f    acc0.0<1;1,0>:f   -inf:f              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {F@2}
        cmp (8|M0)    (ne)f1.1   r52.0<1>:f    acc2.0<1;1,0>:f   -inf:f              
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r9.0<1>:ud    r4.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r11.0<1>:f    r4.0<1;1,0>:f     r9.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r11.0<0;1,0>:f    r11.1<0;1,0>:f   {F@1}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted,F@1}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r62.0<1>:f    r10.0<1;1,0>:f                   {@2,$7}
(W)     mad (1|M0)               r19.0<1>:f    r44.1<0;0>:f      r62.0<0;0>:f      r13.0<0>:f       {Compacted,$7.dst}
        math.exp (8|M0)          r68.0<1>:f    r3.0<1;1,0>:f                    {@2,$8}
(W)     mad (1|M0)               r22.0<1>:f    r19.0<0;0>:f      r62.1<0;0>:f      r13.1<0>:f       {F@1}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r18.0<1>:f    r22.0<0;0>:f      r62.2<0;0>:f      r13.2<0>:f       {F@2}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mad (1|M0)               r23.0<1>:f    r18.0<0;0>:f      r62.3<0;0>:f      r13.3<0>:f       {F@2}
        math.exp (8|M0)          r53.0<1>:f    r4.0<1;1,0>:f                    {@2,$9}
(W)     mad (1|M0)               r2.0<1>:f     r23.0<0;0>:f      r62.4<0;0>:f      r13.4<0>:f       {F@1}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   -r5.7<0;1,0>:f   {Compacted}
(W)     mad (1|M0)               r26.0<1>:f    r2.0<0;0>:f       r62.5<0;0>:f      r13.5<0>:f       {F@2}
        mul (8|M0)               r8.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
(W)     mad (1|M0)               r11.0<1>:f    r26.0<0;0>:f      r62.6<0;0>:f      r13.6<0>:f       {F@2}
        math.exp (8|M0)          r54.0<1>:f    r8.0<1;1,0>:f                    {@2,$10}
(W)     mad (1|M0)               r10.0<1>:f    r11.0<0;0>:f      r62.7<0;0>:f      r13.7<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     mad (1|M0)               r27.0<1>:f    r10.0<0;0>:f      r68.0<0;0>:f      r17.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r30.0<1>:f    r27.0<0;0>:f      r68.1<0;0>:f      r17.1<0>:f       {F@1}
(W)     mad (1|M0)               r19.0<1>:f    r30.0<0;0>:f      r68.2<0;0>:f      r17.2<0>:f       {F@1}
(W)     mad (1|M0)               r22.0<1>:f    r19.0<0;0>:f      r68.3<0;0>:f      r17.3<0>:f       {F@1}
(W)     mad (1|M0)               r18.0<1>:f    r22.0<0;0>:f      r68.4<0;0>:f      r17.4<0>:f       {F@1}
(W)     mad (1|M0)               r23.0<1>:f    r18.0<0;0>:f      r68.5<0;0>:f      r17.5<0>:f       {F@1}
(W)     mad (1|M0)               r2.0<1>:f     r23.0<0;0>:f      r68.6<0;0>:f      r17.6<0>:f       {F@1}
(W)     mad (1|M0)               r3.0<1>:f     r2.0<0;0>:f       r68.7<0;0>:f      r17.7<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mad (1|M0)               r11.0<1>:f    r3.0<0;0>:f       r53.0<0;0>:f      r21.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r10.0<1>:f    r11.0<0;0>:f      r53.1<0;0>:f      r21.1<0>:f       {F@1}
(W)     mad (1|M0)               r26.0<1>:f    r10.0<0;0>:f      r53.2<0;0>:f      r21.2<0>:f       {F@1}
(W)     mad (1|M0)               r27.0<1>:f    r26.0<0;0>:f      r53.3<0;0>:f      r21.3<0>:f       {F@1}
(W)     mad (1|M0)               r19.0<1>:f    r27.0<0;0>:f      r53.4<0;0>:f      r21.4<0>:f       {F@1}
(W)     mad (1|M0)               r22.0<1>:f    r19.0<0;0>:f      r53.5<0;0>:f      r21.5<0>:f       {F@1}
(W)     mad (1|M0)               r18.0<1>:f    r22.0<0;0>:f      r53.6<0;0>:f      r21.6<0>:f       {F@1}
(W)     mad (1|M0)               r23.0<1>:f    r18.0<0;0>:f      r53.7<0;0>:f      r21.7<0>:f       {F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mad (1|M0)               r2.0<1>:f     r23.0<0;0>:f      r54.0<0;0>:f      r25.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r3.0<1>:f     r2.0<0;0>:f       r54.1<0;0>:f      r25.1<0>:f       {F@1}
(W)     mad (1|M0)               r11.0<1>:f    r3.0<0;0>:f       r54.2<0;0>:f      r25.2<0>:f       {F@1}
(W)     mad (1|M0)               r10.0<1>:f    r11.0<0;0>:f      r54.3<0;0>:f      r25.3<0>:f       {F@1}
(W)     mad (1|M0)               r26.0<1>:f    r10.0<0;0>:f      r54.4<0;0>:f      r25.4<0>:f       {F@1}
(W)     mad (1|M0)               r27.0<1>:f    r26.0<0;0>:f      r54.5<0;0>:f      r25.5<0>:f       {F@1}
(W)     mad (1|M0)               r19.0<1>:f    r27.0<0;0>:f      r54.6<0;0>:f      r25.6<0>:f       {F@1}
(W)     mad (1|M0)               r44.2<1>:f    r19.0<0;0>:f      r54.7<0;0>:f      r25.7<0>:f       {F@1}
(~f0.0) goto (8|M0)                          L4768                  L4768                
L1880:
(W)     shl (1|M0)               r2.0<1>:d     r44.0<0;1,0>:d    1:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     math.inv (1|M0)          r44.3<1>:f    r44.2<0;1,0>:f                   {$11}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     1:w               {Compacted,I@1}
(W)     mov (1|M0)               r44.4<1>:d    r45.0<0;1,0>:d                  
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.2<0;1,0>:uw   {Compacted,I@2}
(W)     mach (1|M0)              r56.0<1>:d    r3.0<0;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r44.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted,$11.dst}
(W)     mov (1|M0)               r44.5<1>:d    r46.0<0;1,0>:d                  
(W)     mov (1|M0)               r44.6<1>:d    r45.1<0;1,0>:d                  
(W)     mov (1|M0)               r44.7<1>:d    r46.1<0;1,0>:d                  
(W)     mov (1|M0)               r56.1<1>:d    r45.2<0;1,0>:d                  
(W)     mov (1|M0)               r56.2<1>:f    r46.2<0;1,0>:f                  
(W)     mov (1|M0)               r56.3<1>:f    r45.3<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r56.4<1>:d    r46.3<0;1,0>:d                  
(W)     mov (1|M0)               r56.5<1>:d    r45.4<0;1,0>:d                  
(W)     mov (1|M0)               r56.6<1>:d    r46.4<0;1,0>:d                  
(W)     mov (1|M0)               r56.7<1>:d    r45.5<0;1,0>:d                  
(W)     mov (1|M0)               r57.1<1>:d    r46.5<0;1,0>:d                  
(W)     mov (1|M0)               r57.2<1>:d    r45.6<0;1,0>:d                  
(W)     mov (1|M0)               r57.3<1>:d    r46.6<0;1,0>:d                  
(W)     mov (1|M0)               r57.4<1>:d    r45.7<0;1,0>:d                  
(W)     mov (1|M0)               r57.5<1>:d    r46.7<0;1,0>:d                  
(W)     mov (1|M0)               r57.6<1>:d    r47.0<0;1,0>:d                  
(W)     mov (1|M0)               r57.7<1>:d    r48.0<0;1,0>:d                  
(W)     mov (1|M0)               r58.0<1>:d    r47.1<0;1,0>:d                  
(W)     mov (1|M0)               r58.1<1>:f    r48.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r58.2<1>:f    r47.2<0;1,0>:f                  
(W)     mov (1|M0)               r58.3<1>:d    r48.2<0;1,0>:d                  
(W)     mov (1|M0)               r58.4<1>:d    r47.3<0;1,0>:d                  
(W)     mov (1|M0)               r58.5<1>:d    r48.3<0;1,0>:d                  
(W)     mov (1|M0)               r58.6<1>:d    r47.4<0;1,0>:d                  
(W)     mov (1|M0)               r58.7<1>:d    r48.4<0;1,0>:d                  
(W)     mov (1|M0)               r59.0<1>:d    r47.5<0;1,0>:d                  
(W)     mov (1|M0)               r59.1<1>:d    r48.5<0;1,0>:d                  
(W)     mov (1|M0)               r59.2<1>:d    r47.6<0;1,0>:d                  
(W)     mov (1|M0)               r59.3<1>:d    r48.6<0;1,0>:d                  
(W)     mov (1|M0)               r59.4<1>:d    r47.7<0;1,0>:d                  
(W)     mov (1|M0)               r59.5<1>:d    r48.7<0;1,0>:d                  
(W)     mov (1|M0)               r59.6<1>:d    r49.0<0;1,0>:d                  
(W)     mov (1|M0)               r59.7<1>:d    r50.0<0;1,0>:d                  
(W)     mov (1|M0)               r60.0<1>:d    r49.1<0;1,0>:d                  
(W)     mov (1|M0)               r60.1<1>:f    r50.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r60.2<1>:f    r49.2<0;1,0>:f                  
(W)     mov (1|M0)               r60.3<1>:d    r50.2<0;1,0>:d                  
(W)     mov (1|M0)               r60.4<1>:d    r49.3<0;1,0>:d                  
(W)     mov (1|M0)               r60.5<1>:d    r50.3<0;1,0>:d                  
(W)     mov (1|M0)               r60.6<1>:d    r49.4<0;1,0>:d                  
(W)     mov (1|M0)               r60.7<1>:d    r50.4<0;1,0>:d                  
(W)     mov (1|M0)               r61.0<1>:d    r49.5<0;1,0>:d                  
(W)     mov (1|M0)               r61.1<1>:d    r50.5<0;1,0>:d                  
(W)     mov (1|M0)               r61.2<1>:d    r49.6<0;1,0>:d                  
(W)     mov (1|M0)               r61.3<1>:d    r50.6<0;1,0>:d                  
(W)     mov (1|M0)               r61.4<1>:d    r49.7<0;1,0>:d                  
(W)     mov (1|M0)               r61.5<1>:d    r50.7<0;1,0>:d                  
(W)     mov (1|M0)               r61.6<1>:d    r51.0<0;1,0>:d                  
(W)     mov (1|M0)               r61.7<1>:d    r52.0<0;1,0>:d                  
(W)     mov (1|M0)               r63.0<1>:d    r51.1<0;1,0>:d                  
(W)     mov (1|M0)               r63.1<1>:f    r52.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r63.2<1>:f    r51.2<0;1,0>:f                  
(W)     mov (1|M0)               r63.3<1>:d    r52.2<0;1,0>:d                  
(W)     mov (1|M0)               r63.4<1>:d    r51.3<0;1,0>:d                  
(W)     mov (1|M0)               r63.5<1>:d    r52.3<0;1,0>:d                  
(W)     mov (1|M0)               r63.6<1>:d    r51.4<0;1,0>:d                  
(W)     mov (1|M0)               r63.7<1>:d    r52.4<0;1,0>:d                  
(W)     mov (1|M0)               r64.0<1>:d    r51.5<0;1,0>:d                  
(W)     mov (1|M0)               r64.1<1>:d    r52.5<0;1,0>:d                  
(W)     mov (1|M0)               r64.2<1>:d    r51.6<0;1,0>:d                  
(W)     mov (1|M0)               r64.3<1>:d    r52.6<0;1,0>:d                  
(W)     mov (1|M0)               r64.4<1>:d    r51.7<0;1,0>:d                  
(W)     mov (1|M0)               r64.5<1>:d    r52.7<0;1,0>:d                  
(W)     mov (4|M0)               r66.0<1>:f    r62.0<1;1,0>:f                  
(W)     mov (4|M0)               r65.0<1>:ud   r62.4<1;1,0>:ud                 
(W)     mov (4|M0)               r67.0<1>:f    r68.0<1;1,0>:f                  
(W)     mov (4|M0)               r65.4<1>:f    r68.4<1;1,0>:f                  
(W)     mov (4|M0)               r69.0<1>:f    r53.0<1;1,0>:f                  
(W)     mov (4|M0)               r66.4<1>:f    r53.4<1;1,0>:f                  
(W)     mov (4|M0)               r70.0<1>:f    r54.0<1;1,0>:f                  
(W)     mov (4|M0)               r67.4<1>:f    r54.4<1;1,0>:f                  
(W)     mach (1|M0)              r57.0<1>:d    r44.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
L3072:
        shl (8|M0)               r2.0<1>:d     r55.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r44.4<0;1,0>:d   {Compacted,I@2}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r44.6<0;1,0>:d   {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r56.1<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r4       r3      null:0  a0.2        0x22100500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r7       r6      null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r9       r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r56.3<0;1,0>:d   {Compacted}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r56.5<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r11      r10     null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r13      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r56.7<0;1,0>:d   {Compacted}
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r57.2<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r15      r14     null:0  a0.2        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r17      r16     null:0  a0.2        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r57.4<0;1,0>:d   {Compacted,$13.src}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r57.6<0;1,0>:d   {Compacted,$14.src}
        send.ugm (8|M0)          r18      r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r19      r6      null:0  a0.2        0x22100500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r58.0<0;1,0>:d   {Compacted,$15.src}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r58.2<0;1,0>:d   {Compacted,$0.src}
        send.ugm (8|M0)          r20      r8      null:0  a0.2        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r21      r10     null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r58.4<0;1,0>:d   {Compacted,$1.src}
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r58.6<0;1,0>:d   {Compacted,$2.src}
        send.ugm (8|M0)          r22      r12     null:0  a0.2        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r23      r14     null:0  a0.2        0x22100500           {ExBSO,A@1,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r59.0<0;1,0>:d   {Compacted,$3.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r59.2<0;1,0>:d   {Compacted,$4.src}
        send.ugm (8|M0)          r24      r16     null:0  a0.2        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r25      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r59.4<0;1,0>:d   {Compacted,$5.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r59.6<0;1,0>:d   {Compacted,$6.src}
        send.ugm (8|M0)          r26      r6      null:0  a0.2        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r60.0<0;1,0>:d   {Compacted,$7.src}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r60.2<0;1,0>:d   {Compacted,F@7}
        send.ugm (8|M0)          r28      r10     null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r29      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r60.4<0;1,0>:d   {Compacted,$9.src}
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r60.6<0;1,0>:d   {Compacted,$10.src}
        send.ugm (8|M0)          r30      r14     null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r31      r16     null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r61.0<0;1,0>:d   {Compacted,$11.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r61.2<0;1,0>:d   {Compacted,$13.src}
        send.ugm (8|M0)          r6       r3      null:0  a0.2        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r10      r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r61.4<0;1,0>:d   {Compacted,$15.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r63.0<0;1,0>:d   {Compacted,$2.src}
        send.ugm (8|M0)          r14      r12     null:0  a0.2        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        and (8|M0)               r32.0<1>:d    r4.0<1;1,0>:d     r44.5<0;1,0>:d   {Compacted,$13.dst}
        and (8|M0)               r33.0<1>:d    r7.0<1;1,0>:d     r44.7<0;1,0>:d   {Compacted,$14.dst}
        add (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     r61.6<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   r44.1<0;0>:f      r32.0<1;0>:f      r66.0<0>:f       {Compacted,A@3}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r16      r4      null:0  a0.2        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        and (8|M0)               r36.0<1>:d    r9.0<1;1,0>:d     r56.2<0;1,0>:d   {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r66.1<0>:f       {Compacted}
        send.ugm (8|M0)          r7       r3      null:0  a0.2        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        and (8|M0)               r37.0<1>:d    r11.0<1;1,0>:d    r56.4<0;1,0>:d   {Compacted,$0.dst}
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     r63.2<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r66.2<0>:f       {Compacted,I@3}
        send.ugm (8|M0)          r32      r9      null:0  a0.2        0x22100500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        and (8|M0)               r40.0<1>:d    r13.0<1;1,0>:d    r56.6<0;1,0>:d   {Compacted,$1.dst}
        add (8|M0)               acc2.0<1>:d   r56.0<0;1,0>:d    r55.0<1;1,0>:d  
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     r63.4<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r66.3<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r4       r11     null:0  a0.2        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$3.src}
        and (8|M0)               r8.0<1>:d     r15.0<1;1,0>:d    r57.1<0;1,0>:d   {Compacted,$2.dst}
        add (8|M0)               r36.0<1>:d    r2.0<1;1,0>:d     r63.6<0;1,0>:d   {Compacted,F@2}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   2:w              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r65.0<0>:f       {Compacted}
        send.ugm (8|M0)          r3       r36     null:0  a0.2        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r15.0<1>:d    r2.0<1;1,0>:d     r64.0<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r65.1<0>:f       {Compacted}
        send.ugm (8|M0)          r8       r33     null:0  a0.0        0x22100500           {ExBSO,A@1,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r9       r15     null:0  a0.2        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$4.src}
        and (8|M0)               r12.0<1>:d    r17.0<1;1,0>:d    r57.3<0;1,0>:d   {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     r64.2<0;1,0>:d   {Compacted,$8.src}
        and (8|M0)               r13.0<1>:d    r18.0<1;1,0>:d    r57.5<0;1,0>:d   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r65.2<0>:f       {Compacted,I@3}
        send.ugm (8|M0)          r12      r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r18.0<1>:d    r2.0<1;1,0>:d     r64.4<0;1,0>:d   {Compacted}
        and (8|M0)               r37.0<1>:d    r19.0<1;1,0>:d    r57.7<0;1,0>:d   {Compacted,$5.dst}
        send.ugm (8|M0)          r34      r18     null:0  a0.2        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r65.3<0>:f       {Compacted}
        and (8|M0)               r17.0<1>:d    r20.0<1;1,0>:d    r58.1<0;1,0>:d   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r67.0<0>:f       {Compacted,I@2}
        and (8|M0)               r40.0<1>:d    r21.0<1;1,0>:d    r58.3<0;1,0>:d   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r67.1<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        and (8|M0)               r13.0<1>:d    r22.0<1;1,0>:d    r58.5<0;1,0>:d   {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r67.2<0>:f       {Compacted,I@2}
        and (8|M0)               r36.0<1>:d    r23.0<1;1,0>:d    r58.7<0;1,0>:d   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r67.3<0>:f       {Compacted,I@2}
        and (8|M0)               r20.0<1>:d    r24.0<1;1,0>:d    r59.1<0;1,0>:d   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r65.4<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$10.src}
        and (8|M0)               r33.0<1>:d    r25.0<1;1,0>:d    r59.3<0;1,0>:d   {Compacted,$11.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r65.5<0>:f       {Compacted,I@2}
        and (8|M0)               r21.0<1>:d    r26.0<1;1,0>:d    r59.5<0;1,0>:d   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r65.6<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$13.dst}
        and (8|M0)               r17.0<1>:d    r27.0<1;1,0>:d    r59.7<0;1,0>:d   {Compacted,F@6}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r65.7<0>:f       {Compacted,I@2}
        and (8|M0)               r37.0<1>:d    r28.0<1;1,0>:d    r60.1<0;1,0>:d   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r69.0<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$15.dst}
        and (8|M0)               r40.0<1>:d    r29.0<1;1,0>:d    r60.3<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r69.1<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$0.dst}
        and (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    r60.5<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r69.2<0>:f       {Compacted,I@2}
        and (8|M0)               r24.0<1>:d    r31.0<1;1,0>:d    r60.7<0;1,0>:d   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r69.3<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        and (8|M0)               r20.0<1>:d    r6.0<1;1,0>:d     r61.1<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r66.4<0>:f       {Compacted,I@2}
        and (8|M0)               r25.0<1>:d    r10.0<1;1,0>:d    r61.3<0;1,0>:d   {Compacted,$3.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r66.5<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)               r21.0<1>:d    r14.0<1;1,0>:d    r61.5<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r66.6<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$5.dst}
        and (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    r61.7<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r66.7<0>:f       {Compacted,I@2}
        and (8|M0)               r28.0<1>:d    r7.0<1;1,0>:d     r63.1<0;1,0>:d   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r70.0<0>:f       {Compacted,I@2}
        and (8|M0)               r29.0<1>:d    r32.0<1;1,0>:d    r63.3<0;1,0>:d   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r70.1<0>:f       {Compacted,I@2}
        and (8|M0)               r13.0<1>:d    r4.0<1;1,0>:d     r63.5<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r29.0<1;0>:f      r70.2<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        and (8|M0)               r24.0<1>:d    r3.0<1;1,0>:d     r63.7<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r70.3<0>:f       {Compacted,I@2}
        mul (8|M0)               r14.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$10.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     r64.1<0;1,0>:d   {Compacted,F@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r67.4<0>:f       {Compacted,I@2}
        sync.nop                             null                             {Compacted,$12.src}
        math.exp (8|M0)          r11.0<1>:f    r14.0<1;1,0>:f                   {@2,$13}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r67.5<0>:f       {Compacted,I@1}
        and (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    r64.3<0;1,0>:d   {Compacted,$12.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$13.dst}
        and (8|M0)               r17.0<1>:d    r34.0<1;1,0>:d    r64.5<0;1,0>:d   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r67.6<0>:f       {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r57.0<0;1,0>:d    r55.0<1;1,0>:d  
        sync.nop                             null                             {Compacted,F@2}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {$15}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r67.7<0>:f       {Compacted,I@2}
        add (8|M0)               r55.0<1>:d    r55.0<1;1,0>:d    128:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r44.3<0;1,0>:f   {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r55.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w              
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$15.dst}
        send.ugm (8|M0)          null     r3      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f1.0)  goto.b (8|M0)                        L4768                  L3072                
L4768:
        join (8|M0)                          L4784                                
L4784:
(W)     mov (8|M0)               r127.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L4808:
(W)     mov (16|M0)              null<1>:ud    0xFBCC3D3C:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA4F2F300:ud                             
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
