// pair: two positions per lane (rows 2i and 2i+1), one 16-byte store per lane, group 8, as ocloc compiled it from a scratch .cl; not hand-edited.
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     3:w               {Compacted,A@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     1:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L2200                  L2200                
L376:
(W)     mov (2|M0)               r9.0<1>:ud    r4.4<1;1,0>:ud                  
(W)     addc (1|M0)              r10.0<1>:ud   r4.4<0;1,0>:ud    0x10:ud              {AccWrEn}
(W)     send.ugm (1|M0)          r7       r9      null:0  0x0            0x0210B580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x4t.a64
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r10.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r12.1<2>:ud   r11.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@1}
        add (8|M0)               r14.0<1>:d    r8.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0210A580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x3t.a64
        shr (8|M0)               r15.0<1>:ud   r14.0<1;1,0>:ud   16:w               {I@1}
        add3 (8|M0)              r31.0<1>:d    r8.0<1;0>:d       r5.1<0;0>:d       1:w              
        xor (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    r14.0<1;1,0>:d   {Compacted,I@2}
        shr (8|M0)               r32.0<1>:ud   r31.0<1;1,0>:ud   16:w               {I@2}
(W)     mul (8|M0)               acc0.0<1>:d   r15.0<1;1,0>:d    0x352D:uw              {I@2}
        mach (8|M0)              r15.0<1>:d    r15.0<1;1,0>:d    2146121005:d              
        xor (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    r31.0<1;1,0>:d   {Compacted,I@3}
        shr (8|M0)               r16.0<1>:ud   r15.0<1;1,0>:ud   15:w               {I@2}
(W)     mov (1|M0)               r3.2<1>:hf    -qnan(0x1FF):hf                             
        xor (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r15.0<1;1,0>:d   {Compacted,I@1}
        add (8|M0)               r30.0<1>:d    r8.0<1;1,0>:d     1:w               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r16.0<1;1,0>:d    0xA68B:uw              {I@2}
        mach (8|M0)              r16.0<1>:d    r16.0<1;1,0>:d    -2073254261:d              
(W)     mul (8|M0)               acc0.0<1>:d   r32.0<1;1,0>:d    0x352D:uw             
        mach (8|M0)              r32.0<1>:d    r32.0<1;1,0>:d    2146121005:d              
        shr (8|M0)               acc0.0<1>:ud  r16.0<1;1,0>:ud   16:w               {I@3}
        shr (8|M0)               r33.0<1>:ud   r32.0<1;1,0>:ud   15:w               {I@2}
        bfn.0x96 (8|M0)          acc0.0<1>:ud  r16.0<1;0>:ud     acc0.0<1;0>:ud    r5.2<0>:ud       // s0^s1^s2
        xor (8|M0)               r33.0<1>:d    r33.0<1;1,0>:d    r32.0<1;1,0>:d   {Compacted,I@2}
        shr (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  8:w              
(W)     mul (8|M0)               acc0.0<1>:d   r33.0<1;1,0>:d    0xA68B:uw              {I@2}
        mach (8|M0)              r33.0<1>:d    r33.0<1;1,0>:d    -2073254261:d              
        shl (8|M0)               r52.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        shr (8|M0)               r40.0<1>:ud   r33.0<1;1,0>:ud   16:w               {I@2}
        addc (8|M0)              r54.0<1>:ud   r52.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        bfn.0x96 (8|M0)          acc2.0<1>:ud  r33.0<1;0>:ud     r40.0<1;0>:ud     r5.2<0>:ud       {I@2} // s0^s1^s2
(W)     mov (1|M0)               r3.3<1>:hf    0x1:hf                             
        shr (8|M0)               r35.0<1>:ud   acc2.0<1;1,0>:ud  8:w              
        shr (8|M0)               r53.0<1>:ud   r6.0<1;1,0>:ud    28:w              
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r57.1<2>:ud   r56.0<1;0>:ud     r53.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r57.0<2>:d    r54.0<1;1,0>:d                  
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r7.1<0;1,0>:ud   {$3.dst}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   r7.1<0;1,0>:ud  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<1;1,0>:ud   r7.0<0;1,0>:ud  
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r35.0<1;1,0>:ud   r7.2<0;1,0>:ud  
(f1.1)  sel (8|M0)               r37.0<2>:b    r3.2<0;1,0>:w     0:w               {F@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r18.0<1;1,0>:ud   r7.0<0;1,0>:ud  
(f1.0)  sel (8|M0)               r21.0<2>:b    r3.2<0;1,0>:w     0:w              
(f0.0)  sel (8|M0)               r36.0<2>:b    r3.2<0;1,0>:w     0:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   r7.2<0;1,0>:ud  
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<1;1,0>:ud   r7.3<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r12.8<1>:w    -r37.0<2;1,0>:b                  {I@6}
(f0.1)  sel (8|M0)               r39.0<2>:b    r3.2<0;1,0>:w     0:w              
(f1.1)  sel (8|M0)               r19.0<2>:b    r3.2<0;1,0>:w     0:w              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r18.0<1;1,0>:ud   r7.3<0;1,0>:ud  
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r13.0<0;1,0>:ud  {$4.dst}
        mov (8|M0)               r3.8<1>:w     -r21.0<2;1,0>:b                  {I@7}
(f1.0)  sel (8|M0)               r23.0<2>:b    r3.2<0;1,0>:w     0:w              
        add (8|M0)               r38.0<2>:b    -r36.0<2;1,0>:b   r12.8<1;1,0>:w   {I@7}
        mov (8|M0)               r13.8<1>:w    -r39.0<2;1,0>:b                  {I@7}
(f0.0)  sel (8|M0)               r41.0<2>:b    r3.2<0;1,0>:w     0:w              
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   r13.0<0;1,0>:ud 
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r35.0<1;1,0>:ud   r13.1<0;1,0>:ud 
        add (8|M0)               r22.0<2>:b    -r19.0<2;1,0>:b   r3.8<1;1,0>:w    {I@7}
(f0.1)  sel (8|M0)               r24.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (8|M0)               r5.8<1>:w     -r23.0<2;1,0>:b                  {I@7}
(f1.1)  sel (8|M0)               r42.0<2>:b    r3.2<0;1,0>:w     0:w              
        add (8|M0)               r38.0<2>:b    r38.0<2;1,0>:b    r13.8<1;1,0>:w   {I@7}
        mov (8|M0)               r19.8<1>:w    -r41.0<2;1,0>:b                  {I@7}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r18.0<1;1,0>:ud   r13.1<0;1,0>:ud 
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r35.0<1;1,0>:ud   r13.2<0;1,0>:ud 
(f1.0)  sel (8|M0)               r25.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (8|M0)               r7.8<1>:w     -r24.0<2;1,0>:b                  {I@7}
(f0.0)  sel (8|M0)               r43.0<2>:b    r3.2<0;1,0>:w     0:w              
        add (8|M0)               r22.0<2>:b    r22.0<2;1,0>:b    r5.8<1;1,0>:w    {I@7}
        mov (8|M0)               r21.8<1>:w    -r42.0<2;1,0>:b                  {I@7}
        add (8|M0)               r38.0<2>:b    r38.0<2;1,0>:b    r19.8<1;1,0>:w   {I@7}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r18.0<1;1,0>:ud   r13.2<0;1,0>:ud 
        mov (8|M0)               r9.8<1>:w     -r25.0<2;1,0>:b                  {I@7}
(f0.1)  sel (8|M0)               r26.0<2>:b    r3.2<0;1,0>:w     0:w              
(f1.1)  sel (8|M0)               r44.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (8|M0)               r22.8<1>:w    -r43.0<2;1,0>:b                  {I@7}
        add (8|M0)               r22.0<2>:b    r22.0<2;1,0>:b    r7.8<1;1,0>:w    {I@7}
        add (8|M0)               r38.0<2>:b    r38.0<2;1,0>:b    r21.8<1;1,0>:w   {I@7}
        mov (8|M0)               r10.8<1>:w    -r26.0<2;1,0>:b                  {I@5}
(f1.0)  sel (8|M0)               r27.0<2>:b    r3.2<0;1,0>:w     0:w              
        mov (8|M0)               r23.8<1>:w    -r44.0<2;1,0>:b                  {I@6}
        add (8|M0)               r22.0<2>:b    r22.0<2;1,0>:b    r9.8<1;1,0>:w    {I@5}
        add (8|M0)               r38.0<2>:b    r38.0<2;1,0>:b    r22.8<1;1,0>:w   {I@5}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r30.0<1;1,0>:ud   r5.0<0;1,0>:ud  
        mov (8|M0)               r11.8<1>:w    -r27.0<2;1,0>:b                  {I@5}
        add (8|M0)               r22.0<2>:b    r22.0<2;1,0>:b    r10.8<1;1,0>:w   {I@4}
        add (8|M0)    (ne)f0.1   r45.0<2>:b    r38.0<2;1,0>:b    r23.8<1;1,0>:w   {I@4}
        add (8|M0)               r28.0<2>:b    r22.0<2;1,0>:b    r11.8<1;1,0>:w   {I@2}
(f1.0)  sel (8|M0)               r51.0<2>:b    r3.2<0;1,0>:w     0:w              
        cmp (8|M0)    (ne)f1.1   r29.0<2>:b    r28.0<2;1,0>:b    0:w               {I@2}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r30.0<1;1,0>:ud   r5.0<0;1,0>:ud  
        sel (8|M0)    (lt)f0.0   r46.0<2>:ub   r45.0<2;1,0>:ub   0x2:uw             
        sel (8|M0)    (lt)f0.0   r47.0<2>:ub   r45.0<2;1,0>:ub   0x3:uw             
        sel (8|M0)    (lt)f0.0   r48.0<2>:ub   r45.0<2;1,0>:ub   0x4:uw             
        sel (8|M0)    (lt)f0.0   r49.0<2>:ub   r45.0<2;1,0>:ub   0x5:uw             
        sel (8|M0)    (lt)f0.0   r50.0<2>:ub   r45.0<2;1,0>:ub   0x6:uw             
        mov (8|M0)               r24.8<1>:w    r51.0<2;1,0>:b                   {I@7}
        sel (8|M0)    (lt)f0.0   r60.0<4>:ub   r28.0<2;1,0>:ub   0x4:uw             
        mov (8|M0)               r59.1<4>:b    -r29.0<2;1,0>:b                  {I@7}
(f0.1)  sel (8|M0)               r61.1<4>:b    r3.3<0;1,0>:w     0:w               {F@1}
        sel (8|M0)    (lt)f0.0   r60.1<4>:ub   r28.0<2;1,0>:ub   0x5:uw             
        and (8|M0)               r62.0<4>:b    r48.0<2;1,0>:b    r24.8<1;1,0>:w   {I@5}
        sel (8|M0)    (lt)f0.0   r59.2<4>:ub   r28.0<2;1,0>:ub   0x2:uw             
        and (8|M0)               r61.2<4>:b    r46.0<2;1,0>:b    r24.8<1;1,0>:w  
        sel (8|M0)    (lt)f0.0   r60.2<4>:ub   r28.0<2;1,0>:ub   0x6:uw             
        and (8|M0)               r62.1<4>:b    r49.0<2;1,0>:b    r24.8<1;1,0>:w  
        sel (8|M0)    (lt)f0.0   r59.3<4>:ub   r28.0<2;1,0>:ub   0x3:uw             
        and (8|M0)               r61.3<4>:b    r47.0<2;1,0>:b    r24.8<1;1,0>:w  
        mov (8|M0)               r60.3<4>:b    r28.0<2;1,0>:b                  
        and (8|M0)               r62.2<4>:b    r50.0<2;1,0>:b    r24.8<1;1,0>:w  
        mov (8|M0)               r59.0<4>:b    0:w                              
        mov (8|M0)               r61.0<4>:b    0:w                              
        and (8|M0)               r62.3<4>:b    r45.0<2;1,0>:b    r24.8<1;1,0>:w  
        send.ugm (8|M0)          null     r57     r59:4   0x0            0x04003584           {A@1,$5} // wr:2+4, rd:0; store.ugm.d32x4.a64
L2200:
        join (8|M0)                          L2216                                
L2216:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2240:
(W)     mov (16|M0)              null<1>:ud    0x3D464A34:ud                             
(W)     mov (16|M0)              null<1>:ud    0xBCB5C30D:ud                             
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
