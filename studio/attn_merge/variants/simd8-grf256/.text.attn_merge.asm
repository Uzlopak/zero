// attn_merge, simd8-grf256: as simd8 with 256 GRFs per thread (ocloc -cl-intel-256-GRF-per-thread). Compiled from a throwaway .cl, not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r41.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r2.0<1>:ud    4:w                               {$0.dst}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r41.6<0;1,0>:ud   r3.0<0;1,0>:ud   {$1.dst}
(~f0.0) goto (8|M0)                          L5608                  L5608                
L384:
(W)     mul (1|M0)               acc0.0<1>:d   r41.6<0;1,0>:d    r5.0<0;1,0>:uw   {Compacted}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r3.4<1>:d     r5.2<0;1,0>:d     -1:w              
(W)     mach (1|M0)              r2.0<1>:d     r41.6<0;1,0>:d    r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r3.5<1>:d     r5.1<0;1,0>:d     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:w     8:w               {I@5}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r3.0<1;1,0>:w     r3.4<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r44.0<1>:d    r2.0<0;1,0>:d     r41.1<0;1,0>:d   {Compacted,I@5}
        add (8|M0)               r9.0<1>:d     r3.0<1;1,0>:w     16:w              
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:w     24:w              
        sel (8|M0)    (lt)f0.0   r8.0<1>:ud    r4.0<1;1,0>:ud    r3.4<0;1,0>:ud   {Compacted,I@5}
        cmp (8|M0)    (gt)f0.1   null<1>:ud    r5.2<0;1,0>:ud    r3.0<1;1,0>:w   
(W)     mul (1|M0)               acc0.0<1>:d   r44.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r2.0<1>:ud    r9.0<1;1,0>:ud    r3.4<0;1,0>:ud   {Compacted,I@5}
        sel (8|M0)    (lt)f0.0   r11.0<1>:ud   r10.0<1;1,0>:ud   r3.4<0;1,0>:ud   {Compacted,I@5}
(W)     mach (1|M0)              r6.0<1>:d     r44.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.0<1;1,0>:ud    r5.2<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r9.0<1;1,0>:ud    r5.2<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r10.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        mov (8|M0)               r65.0<1>:d    r1.0<1;1,0>:uw                  
        add (8|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r7.0<1;1,0>:d    {Compacted,I@5}
        add (8|M0)               r8.0<1>:d     r6.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
        add (8|M0)               r2.0<1>:d     r6.0<0;1,0>:d     r2.0<1;1,0>:d    {Compacted}
        add (8|M0)               r11.0<1>:d    r6.0<0;1,0>:d     r11.0<1;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@4}
        mach (8|M0)              r45.0<1>:d    r7.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@5}
        mach (8|M0)              r47.0<1>:d    r8.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r3.10<0;1,0>:uw  {Compacted,I@6}
        add (8|M0)               acc2.0<1>:d   r45.0<1;1,0>:d    r5.1<0;1,0>:d    {I@4}
        mach (8|M0)              r49.0<1>:d    r2.0<1;1,0>:d     r3.5<0;1,0>:d    {Compacted}
        add (8|M0)               r13.0<1>:d    r47.0<1;1,0>:d    r5.1<0;1,0>:d    {Compacted,I@4}
(W)     mul (8|M0)               acc0.0<1>:d   r11.0<1;1,0>:d    r3.10<0;1,0>:uw  {Compacted}
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc2.0<1>:d   r49.0<1;1,0>:d    r5.1<0;1,0>:d    {I@4}
        mach (8|M0)              r51.0<1>:d    r11.0<1;1,0>:d    r3.5<0;1,0>:d    {Compacted}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,I@5}
        send.ugm (8|M0)          r14      r12     null:0  a0.0        0x22201500           {ExBSO,A@4,$3} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        shl (8|M0)               r7.0<1>:d     acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r51.0<1;1,0>:d    r5.1<0;1,0>:d    {I@3}
        send.ugm (8|M0)          r16      r13     null:0  a0.0        0x22201500           {ExBSO,A@3,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r7      null:0  a0.0        0x22201500           {ExBSO,A@2,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        shl (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   2:w              
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud                              {$5.src}
        send.ugm (8|M0)          r20      r6      null:0  a0.0        0x22201500           {ExBSO,A@2,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(f0.1)  sel (8|M0)               r46.0<1>:f    r14.0<1;1,0>:f    -inf:f               {$3.dst}
(W)     mov (1|M0)               r44.1<1>:f    r15.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r58.1<1>:ud   r15.1<0;1,0>:ud                 
(W)     mov (1|M0)               r58.2<1>:ud   r15.2<0;1,0>:ud                 
(f0.0)  sel (8|M0)               r48.0<1>:f    r16.0<1;1,0>:f    -inf:f               {$4.dst}
(W)     mov (1|M0)               r58.3<1>:ud   r15.3<0;1,0>:ud                 
(W)     mov (1|M0)               r58.4<1>:ud   r15.4<0;1,0>:ud                 
(f1.0)  sel (8|M0)               r50.0<1>:f    r18.0<1;1,0>:f    -inf:f               {$5.dst}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r65.0<1;1,0>:ud  {F@1}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   r46.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r58.5<1>:ud   r15.5<0;1,0>:ud                 
(W)     mov (1|M0)               r58.6<1>:ud   r15.6<0;1,0>:ud                 
(W)     mov (1|M0)               r58.7<1>:ud   r15.7<0;1,0>:ud                 
(f1.1)  sel (8|M0)               r52.0<1>:f    r20.0<1;1,0>:f    -inf:f               {$6.dst}
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   acc0.0<1;1,0>:f   r50.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r59.0<1>:ud   r17.0<0;1,0>:ud                 
(W)     mov (1|M0)               r59.1<1>:f    r17.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r59.2<1>:f    r17.2<0;1,0>:f                  
(W)     mov (1|M0)               r59.3<1>:f    r17.3<0;1,0>:f                   {Compacted}
        sel (8|M0)    (ge)f0.0   r7.0<1>:f     acc0.0<1;1,0>:f   r52.0<1;1,0>:f   {Compacted,A@5}
(W)     mov (1|M0)               r59.4<1>:f    r17.4<0;1,0>:f                  
(W)     mov (1|M0)               r59.5<1>:f    r17.5<0;1,0>:f                  
(W)     mov (1|M0)               r59.6<1>:f    r17.6<0;1,0>:f                  
(W)     mov (1|M0)               r59.7<1>:f    r17.7<0;1,0>:f                  
(W)     mov (4|M0)               r3.0<1>:ud    r7.4<1;1,0>:ud                   {F@5}
(W)     mov (1|M0)               r62.0<1>:f    r19.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r62.1<1>:f    r19.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r62.2<1>:f    r19.2<0;1,0>:f                  
(W)     mov (1|M0)               r62.3<1>:f    r19.3<0;1,0>:f                   {Compacted}
(W)     sel (4|M0)    (ge)f0.0   r4.0<1>:f     r7.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     mov (1|M0)               r62.4<1>:f    r19.4<0;1,0>:f                  
(W)     mov (1|M0)               r62.5<1>:f    r19.5<0;1,0>:f                  
(W)     mov (1|M0)               r62.6<1>:f    r19.6<0;1,0>:f                  
(W)     mov (1|M0)               r62.7<1>:f    r19.7<0;1,0>:f                  
(W)     mov (2|M0)               r6.0<1>:ud    r4.2<1;1,0>:ud                   {F@5}
(W)     mov (1|M0)               r63.0<1>:f    r21.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r63.1<1>:f    r21.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r63.2<1>:f    r21.2<0;1,0>:f                  
(W)     mov (1|M0)               r63.3<1>:f    r21.3<0;1,0>:f                   {Compacted}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r4.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (1|M0)               r63.4<1>:f    r21.4<0;1,0>:f                  
(W)     mov (1|M0)               r63.5<1>:f    r21.5<0;1,0>:f                  
(W)     mov (1|M0)               r63.6<1>:f    r21.6<0;1,0>:f                  
(W)     mov (1|M0)               r63.7<1>:f    r21.7<0;1,0>:f                  
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@5}
        add (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    -r5.7<0;1,0>:f   {Compacted,F@1}
        add (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    -r5.7<0;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r50.0<1;1,0>:f    -r5.7<0;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r52.0<1;1,0>:f    -r5.7<0;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r12.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mul (8|M0)               r13.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r53.0<1>:f    r10.0<1;1,0>:f                   {@4,$7}
        math.exp (8|M0)          r54.0<1>:f    r11.0<1;1,0>:f                   {@3,$8}
        math.exp (8|M0)          r55.0<1>:f    r12.0<1;1,0>:f                   {@2,$9}
(W)     mov (1|M0)               r58.0<1>:f    r53.0<0;1,0>:f                   {Compacted,$7.dst}
        math.exp (8|M0)          r56.0<1>:f    r13.0<1;1,0>:f                   {@2,$10}
(W)     mov (1|M0)               r44.2<1>:f    r53.1<0;1,0>:f                  
(W)     mov (1|M0)               r44.3<1>:f    r53.2<0;1,0>:f                  
(W)     mov (1|M0)               r44.4<1>:f    r53.3<0;1,0>:f                  
(W)     mov (1|M0)               r44.5<1>:f    r53.4<0;1,0>:f                  
(W)     mov (1|M0)               r44.6<1>:f    r53.5<0;1,0>:f                  
(W)     mov (1|M0)               r44.7<1>:f    r53.6<0;1,0>:f                  
(W)     mov (1|M0)               r57.0<1>:f    r53.7<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r57.1<1>:f    r54.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     mov (1|M0)               r57.2<1>:f    r54.1<0;1,0>:f                  
(W)     mov (1|M0)               r57.3<1>:f    r54.2<0;1,0>:f                  
(W)     mov (1|M0)               r57.4<1>:f    r54.3<0;1,0>:f                  
(W)     mov (1|M0)               r57.5<1>:f    r54.4<0;1,0>:f                  
(W)     mov (1|M0)               r57.6<1>:f    r54.5<0;1,0>:f                  
(W)     mov (1|M0)               r57.7<1>:f    r54.6<0;1,0>:f                  
(W)     mov (1|M0)               r60.0<1>:f    r54.7<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r60.1<1>:f    r55.0<0;1,0>:f                   {Compacted,$9.dst}
(W)     mov (1|M0)               r60.2<1>:f    r55.1<0;1,0>:f                  
(W)     mov (1|M0)               r60.3<1>:f    r55.2<0;1,0>:f                  
(W)     mov (1|M0)               r60.4<1>:f    r55.3<0;1,0>:f                  
(W)     mov (1|M0)               r60.5<1>:f    r55.4<0;1,0>:f                  
(W)     mov (1|M0)               r60.6<1>:f    r55.5<0;1,0>:f                  
(W)     mov (1|M0)               r60.7<1>:f    r55.6<0;1,0>:f                  
(W)     mov (1|M0)               r61.0<1>:f    r55.7<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r61.1<1>:f    r56.0<0;1,0>:f                   {Compacted,$10.dst}
(W)     mov (1|M0)               r61.2<1>:f    r56.1<0;1,0>:f                  
(W)     mov (1|M0)               r61.3<1>:f    r56.2<0;1,0>:f                  
(W)     mov (1|M0)               r61.4<1>:f    r56.3<0;1,0>:f                  
(W)     mov (1|M0)               r61.5<1>:f    r56.4<0;1,0>:f                  
(W)     mov (1|M0)               r61.6<1>:f    r56.5<0;1,0>:f                  
(W)     mov (1|M0)               r61.7<1>:f    r56.6<0;1,0>:f                  
(W)     mov (1|M0)               r64.0<1>:f    r56.7<0;1,0>:f                   {Compacted}
(~f1.0) goto (8|M0)                          L5608                  L5608                
L2192:
(W)     mov (1|M0)               r64.1<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r11.1<1>:d    r44.0<0;1,0>:d    1:w               {Compacted}
        cmp (8|M0)    (ne)f1.0   r3.0<1>:f     r46.0<1;1,0>:f    -inf:f               {I@2}
        cmp (8|M0)    (ne)f0.1   r6.0<1>:f     r48.0<1;1,0>:f    -inf:f              
        cmp (8|M0)    (ne)f0.0   r8.0<1>:f     r50.0<1;1,0>:f    -inf:f              
(W)     mad (1|M0)               r5.7<1>:f     r64.1<0;0>:f      r58.0<0;0>:f      r44.1<0>:f       {F@4}
(W)     add (1|M0)               r14.0<1>:d    r11.1<0;1,0>:d    1:w               {Compacted,I@1}
        cmp (8|M0)    (ne)f1.1   r10.0<1>:f    r52.0<1;1,0>:f    -inf:f              
        shl (8|M0)               r2.0<1>:d     r45.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r4.0<1>:d     r47.0<1;1,0>:d    2:w               {Compacted}
(W)     mad (1|M0)               r12.0<1>:f    r5.7<0;0>:f       r44.2<0;0>:f      r58.1<0>:f       {F@2}
(W)     mul (1|M0)               acc0.0<1>:d   r14.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted,I@3}
        shl (8|M0)               r7.0<1>:d     r49.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r51.0<1;1,0>:d    2:w               {Compacted}
(W)     mach (1|M0)              r66.0<1>:d    r14.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mad (1|M0)               r13.0<1>:f    r12.0<0;0>:f      r44.3<0;0>:f      r58.2<0>:f       {F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r44.0<0;1,0>:d    r5.2<0;1,0>:uw   {Compacted}
(W)     mov (4|M0)               r74.0<1>:f    r53.0<1;1,0>:f                  
(W)     mov (4|M0)               r74.4<1>:f    r53.4<1;1,0>:f                  
(W)     mov (4|M0)               r75.0<1>:f    r54.0<1;1,0>:f                  
(W)     mad (1|M0)               r16.0<1>:f    r13.0<0;0>:f      r44.4<0;0>:f      r58.3<0>:f       {F@4}
(W)     mov (4|M0)               r75.4<1>:f    r54.4<1;1,0>:f                  
(W)     mov (4|M0)               r76.0<1>:f    r55.0<1;1,0>:f                  
(W)     mov (4|M0)               r76.4<1>:f    r55.4<1;1,0>:f                  
(W)     mov (4|M0)               r77.0<1>:f    r56.0<1;1,0>:f                  
(W)     mad (1|M0)               r17.0<1>:f    r16.0<0;0>:f      r44.5<0;0>:f      r58.4<0>:f       {F@5}
(W)     mov (4|M0)               r77.4<1>:f    r56.4<1;1,0>:f                  
(W)     mov (1|M0)               r64.4<1>:d    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               r64.6<1>:d    r3.1<0;1,0>:d                   
(W)     mov (1|M0)               r66.1<1>:d    r3.2<0;1,0>:d                   
(W)     mad (1|M0)               r20.0<1>:f    r17.0<0;0>:f      r44.6<0;0>:f      r58.5<0>:f       {F@2}
(W)     mov (1|M0)               r66.3<1>:f    r3.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r66.5<1>:d    r3.4<0;1,0>:d                   
(W)     mov (1|M0)               r66.7<1>:d    r3.5<0;1,0>:d                   
(W)     mov (1|M0)               r67.2<1>:d    r3.6<0;1,0>:d                   
(W)     mad (1|M0)               r21.0<1>:f    r20.0<0;0>:f      r44.7<0;0>:f      r58.6<0>:f       {F@2}
(W)     mov (1|M0)               r67.4<1>:d    r3.7<0;1,0>:d                   
(W)     mov (1|M0)               r67.6<1>:d    r6.0<0;1,0>:d                   
(W)     mov (1|M0)               r68.0<1>:d    r6.1<0;1,0>:d                   
(W)     mov (1|M0)               r68.2<1>:f    r6.2<0;1,0>:f                   
(W)     mad (1|M0)               r24.0<1>:f    r21.0<0;0>:f      r57.0<0;0>:f      r58.7<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r68.4<1>:d    r6.3<0;1,0>:d                   
(W)     mov (1|M0)               r68.6<1>:d    r6.4<0;1,0>:d                   
(W)     mov (1|M0)               r69.0<1>:d    r6.5<0;1,0>:d                   
(W)     mov (1|M0)               r69.2<1>:d    r6.6<0;1,0>:d                   
(W)     mad (1|M0)               r25.0<1>:f    r24.0<0;0>:f      r57.1<0;0>:f      r59.0<0>:f       {Compacted,F@1}
(W)     mov (1|M0)               r69.4<1>:d    r6.7<0;1,0>:d                   
(W)     mov (1|M0)               r69.6<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r70.0<1>:d    r8.1<0;1,0>:d                   
(W)     mov (1|M0)               r70.2<1>:f    r8.2<0;1,0>:f                   
(W)     mad (1|M0)               r28.0<1>:f    r25.0<0;0>:f      r57.2<0;0>:f      r59.1<0>:f       {F@2}
(W)     mov (1|M0)               r70.4<1>:d    r8.3<0;1,0>:d                   
(W)     mov (1|M0)               r70.6<1>:d    r8.4<0;1,0>:d                   
(W)     mov (1|M0)               r71.0<1>:d    r8.5<0;1,0>:d                   
(W)     mov (1|M0)               r71.2<1>:d    r8.6<0;1,0>:d                   
(W)     mad (1|M0)               r29.0<1>:f    r28.0<0;0>:f      r57.3<0;0>:f      r59.2<0>:f       {F@1}
(W)     mov (1|M0)               r71.4<1>:d    r8.7<0;1,0>:d                   
(W)     mov (1|M0)               r64.3<1>:d    r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r64.5<1>:d    r2.1<0;1,0>:d                   
(W)     mov (1|M0)               r64.7<1>:d    r2.2<0;1,0>:d                   
(W)     mad (1|M0)               r32.0<1>:f    r29.0<0;0>:f      r57.4<0;0>:f      r59.3<0>:f       {F@1}
(W)     mov (1|M0)               r66.2<1>:d    r2.3<0;1,0>:d                   
(W)     mov (1|M0)               r66.4<1>:f    r2.4<0;1,0>:f                   
(W)     mov (1|M0)               r66.6<1>:d    r2.5<0;1,0>:d                   
(W)     mov (1|M0)               r67.1<1>:d    r2.6<0;1,0>:d                   
(W)     mad (1|M0)               r33.0<1>:f    r32.0<0;0>:f      r57.5<0;0>:f      r59.4<0>:f       {F@2}
(W)     mov (1|M0)               r67.3<1>:d    r2.7<0;1,0>:d                   
(W)     mov (1|M0)               r67.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r67.7<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r68.1<1>:d    r4.2<0;1,0>:d                   
(W)     mad (1|M0)               r5.7<1>:f     r33.0<0;0>:f      r57.6<0;0>:f      r59.5<0>:f       {F@1}
(W)     mov (1|M0)               r68.3<1>:f    r4.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r68.5<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r68.7<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r69.1<1>:d    r4.6<0;1,0>:d                   
(W)     mad (1|M0)               r12.0<1>:f    r5.7<0;0>:f       r57.7<0;0>:f      r59.6<0>:f       {F@2}
(W)     mov (1|M0)               r69.3<1>:d    r4.7<0;1,0>:d                   
(W)     mov (1|M0)               r71.6<1>:d    r10.0<0;1,0>:d                  
(W)     mov (1|M0)               r72.0<1>:d    r10.1<0;1,0>:d                  
(W)     mov (1|M0)               r72.2<1>:f    r10.2<0;1,0>:f                  
(W)     mad (1|M0)               r13.0<1>:f    r12.0<0;0>:f      r60.0<0;0>:f      r59.7<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r72.4<1>:d    r10.3<0;1,0>:d                  
(W)     mov (1|M0)               r72.6<1>:d    r10.4<0;1,0>:d                  
(W)     mov (1|M0)               r73.0<1>:d    r10.5<0;1,0>:d                  
(W)     mov (1|M0)               r73.2<1>:d    r10.6<0;1,0>:d                  
(W)     mad (1|M0)               r16.0<1>:f    r13.0<0;0>:f      r60.1<0;0>:f      r62.0<0>:f       {Compacted,F@1}
(W)     mov (1|M0)               r73.4<1>:d    r10.7<0;1,0>:d                  
(W)     mov (1|M0)               r69.5<1>:d    r7.0<0;1,0>:d                   
(W)     mov (1|M0)               r69.7<1>:d    r7.1<0;1,0>:d                   
(W)     mov (1|M0)               r70.1<1>:d    r7.2<0;1,0>:d                   
(W)     mad (1|M0)               r17.0<1>:f    r16.0<0;0>:f      r60.2<0;0>:f      r62.1<0>:f       {F@1}
(W)     mov (1|M0)               r70.3<1>:f    r7.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r70.5<1>:d    r7.4<0;1,0>:d                   
(W)     mov (1|M0)               r70.7<1>:d    r7.5<0;1,0>:d                   
(W)     mov (1|M0)               r71.1<1>:d    r7.6<0;1,0>:d                   
(W)     mad (1|M0)               r20.0<1>:f    r17.0<0;0>:f      r60.3<0;0>:f      r62.2<0>:f       {F@2}
(W)     mov (1|M0)               r71.3<1>:d    r7.7<0;1,0>:d                   
(W)     mov (1|M0)               r71.5<1>:d    r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r71.7<1>:d    r9.1<0;1,0>:d                   
(W)     mov (1|M0)               r72.1<1>:d    r9.2<0;1,0>:d                   
(W)     mad (1|M0)               r21.0<1>:f    r20.0<0;0>:f      r60.4<0;0>:f      r62.3<0>:f       {F@1}
(W)     mov (1|M0)               r72.3<1>:f    r9.3<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r72.5<1>:d    r9.4<0;1,0>:d                   
(W)     mov (1|M0)               r72.7<1>:d    r9.5<0;1,0>:d                   
(W)     mov (1|M0)               r73.1<1>:d    r9.6<0;1,0>:d                   
(W)     mad (1|M0)               r24.0<1>:f    r21.0<0;0>:f      r60.5<0;0>:f      r62.4<0>:f       {F@2}
(W)     mov (1|M0)               r73.3<1>:d    r9.7<0;1,0>:d                   
(W)     mach (1|M0)              r67.0<1>:d    r44.0<0;1,0>:d    r5.1<0;1,0>:d    {Compacted}
(W)     mad (1|M0)               r25.0<1>:f    r24.0<0;0>:f      r60.6<0;0>:f      r62.5<0>:f       {F@1}
(W)     mad (1|M0)               r28.0<1>:f    r25.0<0;0>:f      r60.7<0;0>:f      r62.6<0>:f       {F@1}
(W)     mad (1|M0)               r29.0<1>:f    r28.0<0;0>:f      r61.0<0;0>:f      r62.7<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r32.0<1>:f    r29.0<0;0>:f      r61.1<0;0>:f      r63.0<0>:f       {Compacted,F@1}
(W)     mad (1|M0)               r33.0<1>:f    r32.0<0;0>:f      r61.2<0;0>:f      r63.1<0>:f       {F@1}
(W)     mad (1|M0)               r5.7<1>:f     r33.0<0;0>:f      r61.3<0;0>:f      r63.2<0>:f       {F@1}
(W)     mad (1|M0)               r12.0<1>:f    r5.7<0;0>:f       r61.4<0;0>:f      r63.3<0>:f       {F@1}
(W)     mad (1|M0)               r13.0<1>:f    r12.0<0;0>:f      r61.5<0;0>:f      r63.4<0>:f       {F@1}
(W)     mad (1|M0)               r16.0<1>:f    r13.0<0;0>:f      r61.6<0;0>:f      r63.5<0>:f       {F@1}
(W)     mad (1|M0)               r17.0<1>:f    r16.0<0;0>:f      r61.7<0;0>:f      r63.6<0>:f       {F@1}
(W)     mad (1|M0)               r11.0<1>:f    r17.0<0;0>:f      r64.0<0;0>:f      r63.7<0>:f       {Compacted,F@1}
(W)     math.inv (1|M0)          r64.2<1>:f    r11.0<0;1,0>:f                   {@1,$11}
L3936:
        shl (8|M0)               r2.0<1>:d     r65.0<1;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r64.3<0;1,0>:d   {Compacted,I@3}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r64.5<0;1,0>:d   {Compacted}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r64.7<0;1,0>:d   {Compacted}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r66.2<0;1,0>:d   {Compacted}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r66.4<0;1,0>:d   {Compacted}
        send.ugm (8|M0)          r4       r3      null:0  a0.2        0x22100500           {ExBSO,A@5,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r7       r6      null:0  a0.2        0x22100500           {ExBSO,A@4,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r9       r8      null:0  a0.2        0x22100500           {ExBSO,A@3,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r11      r10     null:0  a0.2        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r13      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r66.6<0;1,0>:d   {Compacted}
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r67.1<0;1,0>:d   {Compacted}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r67.3<0;1,0>:d   {Compacted,$13.src}
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r67.5<0;1,0>:d   {Compacted,$14.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r67.7<0;1,0>:d   {Compacted,$15.src}
        send.ugm (8|M0)          r15      r14     null:0  a0.2        0x22100500           {ExBSO,A@5,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r17      r16     null:0  a0.2        0x22100500           {ExBSO,A@4,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r18      r3      null:0  a0.2        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r19      r6      null:0  a0.2        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r20      r8      null:0  a0.2        0x22100500           {ExBSO,A@1,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r68.1<0;1,0>:d   {Compacted,$0.src}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r68.3<0;1,0>:d   {Compacted,$1.src}
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r68.5<0;1,0>:d   {Compacted,$2.src}
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r68.7<0;1,0>:d   {Compacted,$3.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r69.1<0;1,0>:d   {Compacted,$4.src}
        send.ugm (8|M0)          r21      r10     null:0  a0.2        0x22100500           {ExBSO,A@5,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r22      r12     null:0  a0.2        0x22100500           {ExBSO,A@4,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r23      r14     null:0  a0.2        0x22100500           {ExBSO,A@3,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r24      r16     null:0  a0.2        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r25      r3      null:0  a0.2        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r6.0<1>:d     r2.0<1;1,0>:d     r69.3<0;1,0>:d   {Compacted,$5.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r69.5<0;1,0>:d   {Compacted,$6.src}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     r69.7<0;1,0>:d   {Compacted,$7.src}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r70.1<0;1,0>:d   {Compacted,$8.src}
        add (8|M0)               r14.0<1>:d    r2.0<1;1,0>:d     r70.3<0;1,0>:d   {Compacted,$9.src}
        send.ugm (8|M0)          r26      r6      null:0  a0.2        0x22100500           {ExBSO,A@5,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r27      r8      null:0  a0.2        0x22100500           {ExBSO,A@4,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r28      r10     null:0  a0.2        0x22100500           {ExBSO,A@3,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r29      r12     null:0  a0.2        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r30      r14     null:0  a0.2        0x22100500           {ExBSO,A@1,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r16.0<1>:d    r2.0<1;1,0>:d     r70.5<0;1,0>:d   {Compacted,$10.src}
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r70.7<0;1,0>:d   {Compacted,$11.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     r71.1<0;1,0>:d   {Compacted,$13.src}
        add (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     r71.3<0;1,0>:d   {Compacted,$15.src}
        send.ugm (8|M0)          r31      r16     null:0  a0.2        0x22100500           {ExBSO,A@4,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r6       r3      null:0  a0.2        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r10      r8      null:0  a0.2        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r12     null:0  a0.2        0x22100500           {ExBSO,A@1,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     r71.7<0;1,0>:d   {Compacted,$2.src}
        and (8|M0)               r32.0<1>:d    r4.0<1;1,0>:d     r64.4<0;1,0>:d   {Compacted,$13.dst}
        and (8|M0)               r33.0<1>:d    r7.0<1;1,0>:d     r64.6<0;1,0>:d   {Compacted,$14.dst}
        and (8|M0)               r36.0<1>:d    r9.0<1;1,0>:d     r66.1<0;1,0>:d   {Compacted,$15.dst}
        add (8|M0)               r4.0<1>:d     r2.0<1;1,0>:d     r71.5<0;1,0>:d   {Compacted}
        and (8|M0)               r37.0<1>:d    r11.0<1;1,0>:d    r66.3<0;1,0>:d   {Compacted,$0.dst}
        mad (8|M0)               acc0.0<1>:f   r64.1<0;0>:f      r32.0<1;0>:f      r74.0<0>:f       {Compacted,I@5}
        and (8|M0)               r40.0<1>:d    r13.0<1;1,0>:d    r66.5<0;1,0>:d   {Compacted,$1.dst}
        send.ugm (8|M0)          r7       r3      null:0  a0.2        0x22100500           {ExBSO,A@5,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r16      r4      null:0  a0.2        0x22100500           {ExBSO,A@3,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     r72.1<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r74.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        and (8|M0)               r8.0<1>:d     r15.0<1;1,0>:d    r66.7<0;1,0>:d   {Compacted,$2.dst}
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     r72.3<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        and (8|M0)               r12.0<1>:d    r17.0<1;1,0>:d    r67.2<0;1,0>:d   {Compacted,$3.dst}
        send.ugm (8|M0)          r32      r9      null:0  a0.2        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r74.2<0>:f       {Compacted}
        add (8|M0)               acc2.0<1>:d   r66.0<0;1,0>:d    r65.0<1;1,0>:d  
        send.ugm (8|M0)          r4       r11     null:0  a0.2        0x22100500           {ExBSO,A@3,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        and (8|M0)               r13.0<1>:d    r18.0<1;1,0>:d    r67.4<0;1,0>:d   {Compacted,$4.dst}
        add (8|M0)               r36.0<1>:d    r2.0<1;1,0>:d     r72.5<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r74.3<0>:f       {Compacted}
        shl (8|M0)               r33.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add (8|M0)               r15.0<1>:d    r2.0<1;1,0>:d     r72.7<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        and (8|M0)               r37.0<1>:d    r19.0<1;1,0>:d    r67.6<0;1,0>:d   {Compacted,F@1}
        send.ugm (8|M0)          r3       r36     null:0  a0.2        0x22100500           {ExBSO,A@4,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r74.4<0>:f       {Compacted}
        and (8|M0)               r17.0<1>:d    r20.0<1;1,0>:d    r68.0<0;1,0>:d   {Compacted,$6.dst}
        send.ugm (8|M0)          r9       r15     null:0  a0.2        0x22100500           {ExBSO,A@3,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        add (8|M0)               r11.0<1>:d    r2.0<1;1,0>:d     r73.1<0;1,0>:d   {Compacted,$8.src}
        add (8|M0)               r18.0<1>:d    r2.0<1;1,0>:d     r73.3<0;1,0>:d   {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r74.5<0>:f       {Compacted}
        send.ugm (8|M0)          r8       r33     null:0  a0.0        0x22100500           {ExBSO,A@1,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        and (8|M0)               r40.0<1>:d    r21.0<1;1,0>:d    r68.2<0;1,0>:d   {Compacted,$7.dst}
        and (8|M0)               r36.0<1>:d    r23.0<1;1,0>:d    r68.6<0;1,0>:d   {Compacted,$9.dst}
        and (8|M0)               r20.0<1>:d    r24.0<1;1,0>:d    r69.0<0;1,0>:d   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r74.6<0>:f       {Compacted}
        send.ugm (8|M0)          r12      r11     null:0  a0.2        0x22100500           {ExBSO,A@1,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        send.ugm (8|M0)          r34      r18     null:0  a0.2        0x22100500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.2]
        and (8|M0)               r33.0<1>:d    r25.0<1;1,0>:d    r69.2<0;1,0>:d   {Compacted,$11.dst}
        and (8|M0)               r21.0<1>:d    r26.0<1;1,0>:d    r69.4<0;1,0>:d   {Compacted,$12.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r74.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        and (8|M0)               r13.0<1>:d    r22.0<1;1,0>:d    r68.4<0;1,0>:d   {Compacted,F@1}
        and (8|M0)               r24.0<1>:d    r31.0<1;1,0>:d    r70.6<0;1,0>:d   {Compacted,$1.dst}
        and (8|M0)               r25.0<1>:d    r10.0<1;1,0>:d    r71.2<0;1,0>:d   {Compacted,$3.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r75.0<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$14.dst}
        and (8|M0)               r37.0<1>:d    r28.0<1;1,0>:d    r70.0<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r75.1<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$13.dst}
        and (8|M0)               r17.0<1>:d    r27.0<1;1,0>:d    r69.6<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r75.2<0>:f       {Compacted,I@7}
        sync.nop                             null                             {Compacted,$15.dst}
        and (8|M0)               r40.0<1>:d    r29.0<1;1,0>:d    r70.2<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r75.3<0>:f       {Compacted,I@7}
        sync.nop                             null                             {Compacted,$0.dst}
        and (8|M0)               r13.0<1>:d    r30.0<1;1,0>:d    r70.4<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r36.0<1;0>:f      r75.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r75.5<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        and (8|M0)               r20.0<1>:d    r6.0<1;1,0>:d     r71.0<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r33.0<1;0>:f      r75.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r75.7<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
        and (8|M0)               r21.0<1>:d    r14.0<1;1,0>:d    r71.4<0;1,0>:d   {Compacted,F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r76.0<0>:f       {Compacted,I@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r37.0<1;0>:f      r76.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r76.2<0>:f       {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r76.3<0>:f       {Compacted,I@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r76.4<0>:f       {Compacted}
        and (8|M0)               r28.0<1>:d    r7.0<1;1,0>:d     r72.0<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        and (8|M0)               r17.0<1>:d    r16.0<1;1,0>:d    r71.6<0;1,0>:d   {Compacted,F@5}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r76.5<0>:f       {Compacted,I@4}
        and (8|M0)               r29.0<1>:d    r32.0<1;1,0>:d    r72.2<0;1,0>:d   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r76.6<0>:f       {Compacted}
        and (8|M0)               r13.0<1>:d    r4.0<1;1,0>:d     r72.4<0;1,0>:d   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r76.7<0>:f       {Compacted,I@5}
        sync.nop                             null                             {Compacted,$9.dst}
        and (8|M0)               r24.0<1>:d    r3.0<1;1,0>:d     r72.6<0;1,0>:d   {Compacted,F@4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r77.0<0>:f       {Compacted,I@4}
        add (8|M0)               acc2.0<1>:d   r67.0<0;1,0>:d    r65.0<1;1,0>:d  
        sync.nop                             null                             {Compacted,$10.dst}
        and (8|M0)               r20.0<1>:d    r9.0<1;1,0>:d     r73.0<0;1,0>:d   {Compacted,F@4}
        add (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    128:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r77.1<0>:f       {Compacted}
        mul (8|M0)               r14.0<1>:f    r8.0<1;1,0>:f     -1.442695e+00:f               {$11.dst}
        shl (8|M0)               r3.0<1>:d     acc2.0<1;1,0>:d   2:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r65.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r29.0<1;0>:f      r77.2<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,F@2}
        math.exp (8|M0)          r11.0<1>:f    r14.0<1;1,0>:f                   {$1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r77.3<0>:f       {Compacted}
        and (8|M0)               r16.0<1>:d    r12.0<1;1,0>:d    r73.2<0;1,0>:d   {Compacted}
        and (8|M0)               r17.0<1>:d    r34.0<1;1,0>:d    r73.4<0;1,0>:d   {Compacted,$12.dst}
        add (8|M0)               r11.0<1>:f    r11.0<1;1,0>:f    1.0:f               {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r77.4<0>:f       {Compacted}
        math.inv (8|M0)          r11.0<1>:f    r11.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r77.5<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r77.6<0>:f       {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r77.7<0>:f       {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r64.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r4.0<1>:f     acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$2.dst}
        send.ugm (8|M0)          null     r3      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(f0.1)  goto.b (8|M0)                        L5608                  L3936                
L5608:
        join (8|M0)                          L5624                                
L5624:
(W)     mov (8|M0)               r255.0<1>:f   r41.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L5648:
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
