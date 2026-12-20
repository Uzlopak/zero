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
(W)     mov (8|M0)               r82.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r82.1<0;1,0>:ud   r4.6<0;1,0>:ud   {A@1}
(~f0.0) goto (8|M0)                          L20584                  L20584                
L304:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x800:uw              {$0.dst}
        mov (8|M0)               r83.0<1>:d    r1.0<1;1,0>:uw                  
(~f0.0) goto (8|M0)                          L624                  L624                
L352:
(W)     shl (1|M0)               r2.0<1>:d     r82.1<0;1,0>:d    13:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r82.1<0;1,0>:ud   19:w               {$1.dst}
(W)     addc (1|M0)              r84.0<1>:ud   r2.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
        mov (8|M0)               r85.0<1>:f    r83.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r84.1<1>:ud   r6.0<0;0>:ud      r3.0<0;0>:ud      r4.1<0>:ud       {I@1}
L424:
        sync.nop                             null                             {Compacted,$2.src}
        shl (8|M0)               r2.0<1>:d     r85.0<1;1,0>:d    2:w               {Compacted,F@1}
        shr (8|M0)               r3.0<1>:ud    r85.0<1;1,0>:ud   30:w              
        addc (8|M0)              r5.0<1>:ud    r84.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r85.0<1;1,0>:ud   0x700:uw             
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r84.1<0;0>:ud     r3.0<1>:ud       {I@4}
        mov (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04100580           {A@1,$3} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$3.dst}
        send.slm (8|M0)          null     r2      r10:1   0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
(~f1.1) goto (8|M0)                          L624                  L624                
L600:
        add (8|M0)               r85.0<1>:d    r85.0<1;1,0>:d    256:w               {Compacted}
(W)     jmpi                                 L424                                
L624:
        join (8|M0)                          L20584                                
L640:
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     shl (1|M0)               r4.7<1>:d     r82.1<0;1,0>:d    11:w              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
(W)     addc (1|M0)              r86.0<1>:ud   r4.7<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r5.0<1>:ud    r82.1<0;1,0>:ud   21:w              
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r87.0<1>:w    r1.0<1;1,0>:w     3:w              
(W)     add3 (1|M0)              r84.2<1>:ud   r7.0<0;0>:ud      r5.0<0;0>:ud      r4.3<0>:ud       {I@2}
(~f1.0) goto (8|M0)                          L7128                  L7128                
L856:
(W)     addc (1|M0)              r88.0<1>:ud   r86.0<0;1,0>:ud   0x7C0:ud              {AccWrEn}
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r89.0<1>:ud   r86.0<0;1,0>:ud   0x7D0:ud              {AccWrEn}
        mov (8|M0)               r7.0<1>:d     r6.0<1;1,0>:uw                   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$5.src}
(W)     addc (1|M0)              r90.0<1>:ud   r86.0<0;1,0>:ud   0x7E0:ud              {AccWrEn}
(W)     add (1|M0)               r84.3<1>:ud   r2.0<0;1,0>:ud    r84.2<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0xAAAB:uw              {I@5}
        mach (8|M0)              r8.0<1>:ud    r7.0<1;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r83.0<1;1,0>:ud   0xAAAB:uw             
        shr (8|M0)               r10.0<1>:ud   r8.0<1;1,0>:ud    1:w               {I@2}
        mach (8|M0)              r11.0<1>:ud   r83.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
        mad (8|M0)               r91.0<1>:w    r6.0<1;0>:w       r10.0<4;2>:w      -3:w               {I@2}
        shr (8|M0)               r12.0<1>:ud   r11.0<1;1,0>:ud   1:w               {I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r91.0<1;1,0>:w    0:w               {I@2}
(W)     add (1|M0)               r84.4<1>:ud   r3.0<0;1,0>:ud    r84.2<0;1,0>:ud 
(W)     add (1|M0)               r84.5<1>:ud   r5.0<0;1,0>:ud    r84.2<0;1,0>:ud 
        and (8|M0)               r92.0<1>:d    r12.0<1;1,0>:d    0xFFFC:uw              {I@4}
(f1.0)  goto (8|M0)                          L3424                  L3424                
L1168:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r91.0<1;1,0>:w    2:w              
(f0.1)  goto (8|M0)                          L2864                  L2864                
L1200:
        shl (8|M0)               r2.0<1>:w     r91.0<1;1,0>:w    1:w              
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                              
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r92.0<1;1,0>:d    r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r88.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r84.3<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r89.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r84.4<0;0>:ud     r6.0<1>:ud      
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r21.0<1>:ud   r90.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r84.5<0;0>:ud     r6.0<1>:ud      
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    2032:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    2048:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    4080:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    6128:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    6144:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    -16:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r92.0<1;1,0>:d    2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8176:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    8304:w              
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    8432:w               {I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    8304:w              
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r8.0<1>:d     r43.0<1;1,0>:d    r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8192:w              
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    8320:w              
        add (8|M0)               r18.0<1>:d    r76.0<1;1,0>:d    8448:w              
        add (8|M0)               r20.0<1>:d    r76.0<1;1,0>:d    8320:w              
        or (8|M0)                r22.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$15.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@2,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$9} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L2864                  L3960                
L2864:
        join (8|M0)                          L3424                                
L2880:
        shl (8|M0)               r2.0<1>:d     r92.0<1;1,0>:d    4:w               {Compacted,$3.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$2.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     2096:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     6192:w              
        sync.nop                             null                             {Compacted,$0.src}
        mov (8|M0)               r6.0<1>:d     r3.0<1;1,0>:uw                   {I@3}
(W)     mov (1|M0)               r10.0<1>:d    48:w                              
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r6.0<1;1,0>:d    {I@2}
        or (8|M0)                r7.0<1>:d     acc2.0<1;1,0>:d   r6.0<1;1,0>:d   
        send.slm (8|M0)          r8       r5      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     4144:w              
        bfn.0xFE (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r6.0<1;0>:ud      r10.0<0>:ud      // s0|s1|s2
        or (8|M0)                r11.0<1>:d    acc0.0<1;1,0>:d   r6.0<1;1,0>:d   
        send.slm (8|M0)          r13      r12     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r17.0<1>:d    r92.0<1;1,0>:d    6:w               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    8240:w               {I@1}
        add (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    8368:w               {$9.src}
        add (8|M0)               r21.0<1>:d    r17.0<1;1,0>:d    8256:w               {$6.src}
        add (8|M0)               r22.0<1>:d    r17.0<1;1,0>:d    8384:w              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r6.0<1;1,0>:d    {$8.src}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        or (8|M0)                r22.0<1>:d    r22.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   -r14.0<1;1,0>:f  {Compacted,$13.dst}
        add (8|M0)               r25.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r16.0<1>:f    r13.0<1;1,0>:f    -acc1.0<1;1,0>:f {$7.src}
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r16:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r21     r24:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r22     r25:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L3424                  L3960                
L3424:
        join (8|M0)                          L3960                                
L3440:
        shl (8|M0)               r2.0<1>:d     r92.0<1;1,0>:d    4:w               {Compacted,$3.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$2.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     2048:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     4096:w              
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     6144:w              
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r3.0<1;1,0>:uw   {$0.src}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@4,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r5      null:0  0x0            0x02100500           {A@3,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r6      null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r13.0<1>:d    r92.0<1;1,0>:d    6:w               {Compacted}
        sync.allrd                           ($7,$15)                
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    8192:w               {I@1}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    8304:w              
        add (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    8320:w              
        sync.nop                             null                             {Compacted,$14.src}
        add (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    8432:w               {$8.src}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$12.dst}
        sync.allrd                           ($4,$6)                
        or (8|M0)                r21.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r17.0<1>:d    acc2.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted}
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {$9.src}
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f {$10.src}
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {A@3,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r12:1   0x0            0x02000504           {A@2,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r21     r20:1   0x0            0x02000504           {A@2,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r22:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
L3960:
        join (8|M0)                          L7128                                
L3976:
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
(~f1.1) goto (8|M0)                          L7128                  L7128                
L4008:
        add (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     256:w               {$3.src}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r3.0<1>:uw    r2.0<1;1,0>:uw    2:w               {I@1}
        mov (8|M0)               r9.0<1>:d     r2.0<1;1,0>:uw                  
        mov (8|M0)               r5.0<1>:d     r3.0<1;1,0>:uw                   {I@2}
(W)     mul (8|M0)               acc0.0<1>:ud  r5.0<1;1,0>:ud    0xAAAB:uw              {I@1}
        mach (8|M0)              r6.0<1>:ud    r5.0<1;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn,$0.src}
(W)     mul (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    0xAAAB:uw             
        shr (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    1:w               {I@2}
        mach (8|M0)              r10.0<1>:ud   r9.0<1;1,0>:ud    0xAAAAAAAB:ud              {AccWrEn}
        mad (8|M0)               r93.0<1>:w    r3.0<1;0>:w       r8.0<4;2>:w       -3:w               {I@2}
        sync.nop                             null                             {Compacted,$11.src}
        shr (8|M0)               r11.0<1>:ud   r10.0<1;1,0>:ud   1:w               {I@2}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r93.0<1;1,0>:w    0:w               {I@2}
        and (8|M0)               r94.0<1>:d    r11.0<1;1,0>:d    0xFFFC:uw              {I@2}
(f1.0)  goto (8|M0)                          L6568                  L6568                
L4248:
        cmp (8|M0)    (eq)f0.1   null<1>:w     r93.0<1;1,0>:w    2:w              
(f0.1)  goto (8|M0)                          L6000                  L6000                
L4280:
        shl (8|M0)               r2.0<1>:w     r93.0<1;1,0>:w    1:w              
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                               {$9.src}
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r94.0<1;1,0>:d    r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r88.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r84.3<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r89.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r84.4<0;0>:ud     r6.0<1>:ud      
        sync.allrd                           ($7,$15)                
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M0)              r21.0<1>:ud   r90.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,$6.src}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$0.src}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r84.5<0;0>:ud     r6.0<1>:ud       {$10.src}
        sync.allrd                           ($8,$14)                
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    2032:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    2048:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    4080:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    6128:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    6144:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    -16:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r94.0<1;1,0>:d    2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8176:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    8304:w              
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    8432:w               {I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    8304:w              
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r8.0<1>:d     r43.0<1;1,0>:d    r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8192:w              
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    8320:w              
        add (8|M0)               r18.0<1>:d    r76.0<1;1,0>:d    8448:w               {$12.src}
        add (8|M0)               r20.0<1>:d    r76.0<1;1,0>:d    8320:w              
        or (8|M0)                r22.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$4.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L6000                  L7128                
L6000:
        join (8|M0)                          L6568                                
L6016:
        shl (8|M0)               r2.0<1>:d     r94.0<1;1,0>:d    4:w               {Compacted,$12.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$11.src}
        shl (8|M0)               r13.0<1>:d    r94.0<1;1,0>:d    6:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<1;1,0>:uw   {Compacted,I@2}
        add (8|M0)               r15.0<1>:d    r13.0<1;1,0>:d    8240:w               {I@2}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   2096:w              
        or (8|M0)                r6.0<1>:d     acc0.0<1;1,0>:d   6192:w               {$10.src}
        send.slm (8|M0)          r7       r5      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r9.0<1>:d     acc0.0<1;1,0>:d   48:w              
        or (8|M0)                r2.0<1>:d     acc0.0<1;1,0>:d   4144:w              
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$15)                
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    8368:w               {$7.src}
        add (8|M0)               r17.0<1>:d    r13.0<1;1,0>:d    8256:w              
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     -r7.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    8384:w              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        or (8|M0)                r15.0<1>:d    r15.0<1;1,0>:d    r3.0<1;1,0>:uw  
        or (8|M0)                r16.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r18.0<1>:d    acc2.0<1;1,0>:d   r3.0<1;1,0>:uw  
        sync.allrd                           ($3,$13)                
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   -r11.0<1;1,0>:f  {Compacted,$9.dst}
        sync.allrd                           ($0,$4)                
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$6.src}
        sync.allrd                           ($2,$14)                
        add (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r8.0<1>:f     r10.0<1;1,0>:f    -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r15     r19:1   0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r16     r8:1    0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r17     r20:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r18     r21:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L6568                  L7128                
L6568:
        join (8|M0)                          L7128                                
L6584:
        shl (8|M0)               r2.0<1>:d     r94.0<1;1,0>:d    4:w               {Compacted,$12.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$11.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     2048:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     4096:w              
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     6144:w              
        sync.nop                             null                             {Compacted,$15.src}
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r3.0<1;1,0>:uw   {$10.src}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@4,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r5      null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r6      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r13.0<1>:d    r94.0<1;1,0>:d    6:w               {Compacted}
        sync.allrd                           ($1,$7)                
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    8192:w               {I@1}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    8304:w              
        add (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    8320:w              
        sync.allrd                           ($0,$2,$14)                
        add (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    8432:w               {$8.src}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$11.dst}
        sync.allrd                           ($4,$6)                
        or (8|M0)                r21.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r17.0<1>:d    acc2.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted}
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {$9.src}
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {A@3,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r12:1   0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r21     r20:1   0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r22:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L7128:
        join (8|M0)                          L20584                                
L7144:
        sync.allrd                           ($3,$12)                
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
        sync.allrd                           ($2,$11)                
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$5.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        add (8|M0)               r5.0<1>:d     r83.0<1;1,0>:d    256:w               {Compacted}
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x120:uw             
        shr (8|M0)               r96.0<1>:ud   r5.0<1;1,0>:ud    2:w               {I@2}
        shr (8|M0)               r95.0<1>:uw   r1.0<1;1,0>:uw    2:w              
(W)     mov (1|M0)               r84.6<1>:d    1008:w                              
        mov (8|M0)               r97.0<1>:w    r96.0<2;1,0>:w                   {I@3}
(~f0.1) goto (8|M0)                          L13576                  L13576                
L7368:
(W)     addc (1|M0)              r98.0<1>:ud   r86.0<0;1,0>:ud   0x700:ud              {AccWrEn}
        sync.allrd                           ($0,$10)                
        mov (8|M0)               r6.0<1>:d     r95.0<1;1,0>:uw                  {I@5}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r99.0<1>:ud   r86.0<0;1,0>:ud   0x740:ud              {AccWrEn}
(W)     add (1|M0)               r84.7<1>:ud   r2.0<0;1,0>:ud    r84.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$7.src}
(W)     addc (1|M0)              r100.0<1>:ud  r86.0<0;1,0>:ud   0x780:ud              {AccWrEn}
(W)     add (1|M0)               r86.1<1>:ud   r3.0<0;1,0>:ud    r84.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    0x8E39:uw             
        mach (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    0x38E38E39:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r83.0<1;1,0>:ud   0x8E39:uw             
        sync.nop                             null                             {Compacted,$15.src}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    1:w               {I@2}
        mach (8|M0)              r9.0<1>:ud    r83.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn}
        mad (8|M0)               r101.0<1>:w   r95.0<1;0>:w      r8.0<4;2>:w       -9:w               {I@2}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r101.0<1;1,0>:w   0:w               {I@2}
(W)     add (1|M0)               r86.2<1>:ud   r5.0<0;1,0>:ud    r84.2<0;1,0>:ud 
        and (8|M0)               r102.0<1>:d   r10.0<1;1,0>:d    0xFFF0:uw              {I@3}
(f1.1)  goto (8|M0)                          L9992                  L9992                
L7680:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r101.0<1;1,0>:w   8:w              
(f1.0)  goto (8|M0)                          L9416                  L9416                
L7712:
        shl (8|M0)               r2.0<1>:w     r101.0<1;1,0>:w   1:w              
        sync.allrd                           ($3,$4)                
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                               {$9.src}
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r102.0<1;1,0>:d   r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r98.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r84.7<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r99.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r86.1<0;0>:ud     r6.0<1>:ud       {$14.src}
        sync.allrd                           ($1,$7,$15)                
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.allrd                           ($0,$10)                
        addc (8|M0)              r21.0<1>:ud   r100.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$6.src}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r86.2<0;0>:ud     r6.0<1>:ud      
        sync.allrd                           ($8,$14)                
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    10224:w              
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    10240:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    12272:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    12288:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    14320:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    14336:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$12} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    8176:w              
        shl (8|M0)               r58.0<1>:d    r102.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    -16:w               {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    496:w               {Compacted}
        sync.nop                             null                             {Compacted,$5.src}
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    1008:w               {Compacted,I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    496:w               {Compacted}
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    8192:w              
        add (8|M0)               r19.0<1>:d    r75.0<1;1,0>:d    512:w               {Compacted}
        or (8|M0)                r9.0<1>:d     acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r76.0<1;1,0>:d    1024:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r76.0<1;1,0>:d    512:w               {Compacted}
        or (8|M0)                r22.0<1>:d    r75.0<1;1,0>:d    r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@5}
        or (8|M0)                r18.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw  {$12.src}
        or (8|M0)                r20.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$13.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {$6} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {$6.dst}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@3,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L9416                  L10472                
L9416:
        join (8|M0)                          L9992                                
L9432:
        shl (8|M0)               r2.0<1>:d     r102.0<1;1,0>:d   4:w               {Compacted,$3.src}
        shl (8|M0)               r5.0<1>:w     r87.0<1;1,0>:w    2:w              
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     10480:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     14576:w              
        sync.nop                             null                             {Compacted,$2.src}
        or (8|M0)                r3.0<1>:d     acc0.0<1;1,0>:d   r5.0<1;1,0>:uw   {I@3}
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r5.0<1;1,0>:uw   {$0.src}
        send.slm (8|M0)          r7       r3      null:0  0x0            0x02100500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r8       r6      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     8432:w              
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     12528:w              
        or (8|M0)                r9.0<1>:d     acc0.0<1;1,0>:d   r5.0<1;1,0>:uw  
        or (8|M0)                r10.0<1>:d    acc2.0<1;1,0>:d   r5.0<1;1,0>:uw  
        send.slm (8|M0)          r11      r9      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r15.0<1>:d    r102.0<1;1,0>:d   6:w               {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     r8.0<1;1,0>:f    {Compacted,$15.dst}
        add (8|M0)               acc1.0<1>:f   r8.0<1;1,0>:f     -r7.0<1;1,0>:f   {Compacted}
        or (8|M0)                acc2.0<1>:d   r15.0<1;1,0>:d    r5.0<1;1,0>:uw   {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        sync.allrd                           ($0,$9,$14)                
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   240:w               {$8.src}
        sync.nop                             null                             {Compacted,$13.src}
        or (8|M0)                r20.0<1>:d    acc2.0<1;1,0>:d   752:w               {$15.src}
        sync.allrd                           ($7,$10)                
        or (8|M0)                r22.0<1>:d    acc2.0<1;1,0>:d   256:w               {$6.src}
        or (8|M0)                r24.0<1>:d    acc2.0<1;1,0>:d   768:w              
        add (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   -r12.0<1;1,0>:f  {Compacted,$5.dst}
        add (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($1,$8)                
        add (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,$12.src}
        add (8|M0)               r14.0<1>:f    r11.0<1;1,0>:f    -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r19     r18:1   0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r14:1   0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {$13} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r24     r23:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L9992                  L10472                
L9992:
        join (8|M0)                          L10472                                
L10008:
        shl (8|M0)               r2.0<1>:d     r102.0<1;1,0>:d   4:w               {Compacted,$3.src}
        shl (8|M0)               r5.0<1>:w     r87.0<1;1,0>:w    2:w              
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     8192:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     10240:w              
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     12288:w               {$2.src}
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     14336:w              
        or (8|M0)                r3.0<1>:d     acc0.0<1;1,0>:d   r5.0<1;1,0>:uw   {I@5}
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r5.0<1;1,0>:uw   {$0.src}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r5.0<1;1,0>:uw   {I@4}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r5.0<1;1,0>:uw   {I@4}
        send.slm (8|M0)          r9       r3      null:0  0x0            0x02100500           {A@4,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r6      null:0  0x0            0x02100500           {A@3,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r7      null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r8      null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r13.0<1>:d    r102.0<1;1,0>:d   6:w               {Compacted}
        sync.allrd                           ($1,$7,$8,$15)                
        or (8|M0)                r16.0<1>:d    r13.0<1;1,0>:d    r5.0<1;1,0>:uw   {I@1}
        sync.allrd                           ($4,$11)                
        or (8|M0)                r17.0<1>:d    r16.0<1;1,0>:d    496:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$10.src}
        or (8|M0)                r18.0<1>:d    r16.0<1;1,0>:d    512:w               {Compacted,$12.src}
        or (8|M0)                r21.0<1>:d    r16.0<1;1,0>:d    1008:w               {Compacted,$13.src}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f  {$14.src}
        sync.nop                             null                             {Compacted,$12.src}
        add (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f {$14.src}
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {A@3,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r12:1   0x0            0x02000504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r16     r19:1   0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r21     r20:1   0x0            0x02000504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32.a32
L10472:
        join (8|M0)                          L13576                                
L10488:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x20:uw             
(~f0.1) goto (8|M0)                          L13576                  L13576                
L10520:
(W)     mul (8|M0)               acc0.0<1>:ud  r96.0<1;1,0>:ud   0x8E39:uw             
        mach (8|M0)              r2.0<1>:ud    r96.0<1;1,0>:ud   0x38E38E39:ud              {AccWrEn,$3.src}
        sync.nop                             null                             {Compacted,$2.src}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    1:w               {I@1}
        shl (8|M0)               r5.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted}
        mad (8|M0)               r103.0<1>:w   r97.0<1;0>:w      r3.0<4;2>:w       -9:w               {I@2}
        and (8|M0)               r104.0<1>:d   r5.0<1;1,0>:d     0xFFF0:uw              {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r103.0<1;1,0>:w   0:w               {I@2}
(f1.1)  goto (8|M0)                          L13024                  L13024                
L10648:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r103.0<1;1,0>:w   8:w              
(f1.0)  goto (8|M0)                          L12376                  L12376                
L10680:
        shl (8|M0)               r2.0<1>:w     r103.0<1;1,0>:w   1:w              
        sync.allrd                           ($0,$3,$4,$14)                
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                               {$9.src}
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r104.0<1;1,0>:d   r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r98.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r84.7<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r99.0<0;1,0>:ud   r5.0<1;1,0>:ud   {AccWrEn,Compacted,$12.src}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r86.1<0;0>:ud     r6.0<1>:ud      
        sync.allrd                           ($1,$7,$8,$9,$15)                
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.allrd                           ($10,$13)                
        addc (8|M0)              r21.0<1>:ud   r100.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$6.src}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r86.2<0;0>:ud     r6.0<1>:ud      
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    10224:w              
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    10240:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    12272:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    12288:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    14320:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    14336:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$13} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    8176:w              
        shl (8|M0)               r58.0<1>:d    r104.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    -16:w               {Compacted,I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    496:w               {Compacted}
        sync.allrd                           ($1,$5)                
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    1008:w               {Compacted,I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    496:w               {Compacted}
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    8192:w              
        add (8|M0)               r19.0<1>:d    r75.0<1;1,0>:d    512:w               {Compacted,$11.src}
        or (8|M0)                r9.0<1>:d     acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r76.0<1;1,0>:d    1024:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r76.0<1;1,0>:d    512:w               {Compacted}
        or (8|M0)                r22.0<1>:d    r75.0<1;1,0>:d    r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@5}
        or (8|M0)                r18.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw  {$12.src}
        or (8|M0)                r20.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$12.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$13.dst}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@1}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$2.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$3} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$6} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r10      r9      null:0  0x0            0x02100500           {$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    acc0.0<1;1,0>:f  {$9.dst}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@3,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L12376                  L13576                
L12376:
        join (8|M0)                          L13024                                
L12392:
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   4:w               {Compacted,$8.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$7.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     10480:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     14576:w              
        sync.allrd                           ($0,$3)                
        mov (8|M0)               r6.0<1>:d     r3.0<1;1,0>:uw                   {I@3}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     8432:w              
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r6.0<1;1,0>:d    {I@2}
        or (8|M0)                r7.0<1>:d     acc2.0<1;1,0>:d   r6.0<1;1,0>:d   
        send.slm (8|M0)          r8       r5      null:0  0x0            0x02100500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$11} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     12528:w              
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted}
        or (8|M0)                r11.0<1>:d    acc0.0<1;1,0>:d   r6.0<1;1,0>:d    {$11.src}
        send.slm (8|M0)          r12      r10     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r11     null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$8,$9,$15)                
        shl (8|M0)               r16.0<1>:w    r1.0<1;1,0>:w     2:w               {$7.src}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$5.dst}
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r18.0<1>:d    r104.0<1;1,0>:d   6:w               {Compacted,$12.src}
        sync.allrd                           ($2,$4,$13,$14)                
(W)     mov (1|M0)               r21.0<1>:d    240:w                               {$6.src}
(W)     mov (1|M0)               r23.0<1>:d    752:w                              
(W)     mov (1|M0)               r24.0<1>:d    256:w                              
(W)     mov (1|M0)               r26.0<1>:d    768:w                              
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r20.0<1>:d    r16.0<1;1,0>:uw                  {I@6}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        bfn.0xFE (8|M0)          r31.0<1>:ud   r18.0<1;0>:ud     r6.0<1;0>:ud      r24.0<0>:ud      {I@3} // s0|s1|s2
        bfn.0xFE (8|M0)          r33.0<1>:ud   r18.0<1;0>:ud     r6.0<1;0>:ud      r26.0<0>:ud      {I@3} // s0|s1|s2
        bfn.0xFE (8|M0)          r28.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r21.0<0>:ud      {I@3} // s0|s1|s2
        bfn.0xFE (8|M0)          r29.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r23.0<0>:ud      // s0|s1|s2
        add (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   -r13.0<1;1,0>:f  {Compacted,$13.dst}
        add (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$12.dst}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r28     r27:1   0x0            0x02000504           {A@2,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r29     r15:1   0x0            0x02000504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r31     r30:1   0x0            0x02000504           {$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r33     r32:1   0x0            0x02000504           {$3} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L13024                  L13576                
L13024:
        join (8|M0)                          L13576                                
L13040:
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   4:w               {Compacted,$8.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$7.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     8192:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     10240:w              
        add (8|M0)               r8.0<1>:d     r2.0<1;1,0>:d     12288:w              
        add (8|M0)               r9.0<1>:d     r2.0<1;1,0>:d     14336:w              
        sync.allrd                           ($0,$3)                
        mov (8|M0)               r6.0<1>:d     r3.0<1;1,0>:uw                   {I@5}
        shl (8|M0)               r14.0<1>:w    r1.0<1;1,0>:w     2:w               {$12.src}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r6.0<1;1,0>:d    {I@2}
        or (8|M0)                r7.0<1>:d     acc2.0<1;1,0>:d   r6.0<1;1,0>:d   
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        or (8|M0)                r9.0<1>:d     r9.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted}
        send.slm (8|M0)          r10      r5      null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r7      null:0  0x0            0x02100500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r8      null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r9      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$8,$10,$11,$12,$15)                
        shl (8|M0)               r18.0<1>:d    r104.0<1;1,0>:d   6:w               {Compacted,$7.src}
        sync.allrd                           ($2,$4,$7,$13,$14)                
(W)     mov (1|M0)               r21.0<1>:d    496:w                               {$6.src}
(W)     mov (1|M0)               r22.0<1>:d    512:w                              
        mov (8|M0)               r20.0<1>:d    r14.0<1;1,0>:uw                  {$9.src}
        or (8|M0)                r25.0<1>:d    r18.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc1.0<1>:f   r11.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted,$7.dst}
        bfn.0xFE (8|M0)          r26.0<1>:ud   r18.0<1;0>:ud     r6.0<1;0>:ud      r22.0<0>:ud      {I@3} // s0|s1|s2
        bfn.0xFE (8|M0)          r23.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r21.0<0>:ud      {I@3} // s0|s1|s2
        bfn.0xFE (8|M0)          r29.0<1>:ud   r18.0<1;0>:ud     r20.0<1;0>:ud     r84.6<0>:ud      // s0|s1|s2
        add (8|M0)               r12.0<1>:f    r10.0<1;1,0>:f    -r12.0<1;1,0>:f  {Compacted}
        add (8|M0)               r24.0<1>:f    r13.0<1;1,0>:f    -r11.0<1;1,0>:f  {Compacted}
        add (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r23     r12:1   0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r26     r24:1   0x0            0x02000504           {A@3,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r25     r27:1   0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r29     r28:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L13576:
        join (8|M0)                          L20584                                
L13592:
        sync.allrd                           ($3,$8)                
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$5} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$2.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$5.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$11} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x108:uw             
(~f0.1) goto (8|M0)                          L20120                  L20120                
L13736:
(W)     addc (1|M0)              r105.0<1>:ud  r86.0<0;1,0>:ud   0x400:ud              {AccWrEn}
        sync.allrd                           ($3,$10)                
        mov (8|M0)               r6.0<1>:d     r95.0<1;1,0>:uw                  {$0.src}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r106.0<1>:ud  r86.0<0;1,0>:ud   0x500:ud              {AccWrEn}
(W)     add (1|M0)               r86.3<1>:ud   r2.0<0;1,0>:ud    r84.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$11.src}
(W)     addc (1|M0)              r107.0<1>:ud  r86.0<0;1,0>:ud   0x600:ud              {AccWrEn}
(W)     add (1|M0)               r86.4<1>:ud   r3.0<0;1,0>:ud    r84.2<0;1,0>:ud  {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (8|M0)               acc0.0<1>:ud  r6.0<1;1,0>:ud    0x83E1:uw             
        mach (8|M0)              r7.0<1>:ud    r6.0<1;1,0>:ud    0x3E0F83E1:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r83.0<1;1,0>:ud   0x83E1:uw             
        sync.nop                             null                             {Compacted,$15.src}
        shr (8|M0)               r8.0<1>:ud    r7.0<1;1,0>:ud    3:w               {I@2}
        mach (8|M0)              r9.0<1>:ud    r83.0<1;1,0>:ud   0x3E0F83E1:ud              {AccWrEn}
        mad (8|M0)               r108.0<1>:w   r95.0<1;0>:w      r8.0<4;2>:w       -33:w               {I@2}
        shl (8|M0)               r10.0<1>:d    r9.0<1;1,0>:d     1:w               {Compacted,I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r108.0<1;1,0>:w   0:w               {I@2}
(W)     add (1|M0)               r86.5<1>:ud   r5.0<0;1,0>:ud    r84.2<0;1,0>:ud 
        and (8|M0)               r109.0<1>:d   r10.0<1;1,0>:d    0xFFC0:uw              {I@3}
(f1.1)  goto (8|M0)                          L16408                  L16408                
L14048:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r108.0<1;1,0>:w   32:w              
(f1.0)  goto (8|M0)                          L15816                  L15816                
L14080:
        shl (8|M0)               r2.0<1>:w     r108.0<1;1,0>:w   1:w              
        sync.allrd                           ($0,$3,$4,$10,$14,$15)                
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                               {$9.src}
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r109.0<1;1,0>:d   r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r105.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r86.3<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r106.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$12.src}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r86.4<0;0>:ud     r6.0<1>:ud       {$1.src}
        sync.allrd                           ($1,$7,$8,$9)                
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$13.src}
        addc (8|M0)              r21.0<1>:ud   r107.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$6.src}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r86.5<0;0>:ud     r6.0<1>:ud      
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    2032:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    2048:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    4080:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    6128:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    6144:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    -16:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r109.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8176:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    10224:w              
        sync.allrd                           ($1,$5,$6)                
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    12272:w               {I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    10224:w              
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r8.0<1>:d     r43.0<1;1,0>:d    r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8192:w              
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    10240:w              
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r18.0<1>:d    r76.0<1;1,0>:d    12288:w               {$12.src}
        add (8|M0)               r20.0<1>:d    r76.0<1;1,0>:d    10240:w              
        or (8|M0)                r22.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$9.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$15} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$4} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {$5} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@2,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L15816                  L16960                
L15816:
        join (8|M0)                          L16408                                
L15832:
        shl (8|M0)               r2.0<1>:d     r109.0<1;1,0>:d   4:w               {Compacted,$10.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$4.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     3056:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     7152:w              
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r6.0<1>:d     r3.0<1;1,0>:uw                   {I@3}
        add (8|M0)               r10.0<1>:d    r2.0<1;1,0>:d     5104:w              
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r6.0<1;1,0>:d    {I@2}
        or (8|M0)                r7.0<1>:d     acc2.0<1;1,0>:d   r6.0<1;1,0>:d   
        send.slm (8|M0)          r8       r5      null:0  0x0            0x02100500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r7      null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($0,$7)                
        bfn.0xFE (8|M0)          r11.0<1>:ud   r2.0<1;0>:ud      r6.0<1;0>:ud      r84.6<0>:ud      {$11.src} // s0|s1|s2
        or (8|M0)                r10.0<1>:d    r10.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted}
        send.slm (8|M0)          r12      r11     null:0  0x0            0x02100500           {A@2,$3} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r10     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allrd                           ($1,$8,$9,$12)                
        shl (8|M0)               r16.0<1>:d    r109.0<1;1,0>:d   6:w               {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$1.dst}
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r16.0<1;1,0>:d    9200:w               {I@1}
        sync.allrd                           ($4,$11,$13)                
        add (8|M0)               r19.0<1>:d    r16.0<1;1,0>:d    11248:w               {$3.src}
        add (8|M0)               r20.0<1>:d    r16.0<1;1,0>:d    9216:w               {$10.src}
        sync.nop                             null                             {Compacted,$10.src}
        add (8|M0)               r21.0<1>:d    r16.0<1;1,0>:d    11264:w               {$6.src}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        or (8|M0)                r18.0<1>:d    acc2.0<1;1,0>:d   r6.0<1;1,0>:d   
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r6.0<1;1,0>:d    {Compacted,I@4}
        add (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   -r13.0<1;1,0>:f  {Compacted,$6.dst}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        add (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r18     r22:1   0x0            0x02000504           {A@2,$7} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r15:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r20     r23:1   0x0            0x02000504           {$9} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r21     r24:1   0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L16408                  L16960                
L16408:
        join (8|M0)                          L16960                                
L16424:
        shl (8|M0)               r2.0<1>:d     r109.0<1;1,0>:d   4:w               {Compacted,$10.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$4.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     2048:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     4096:w              
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     6144:w              
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r3.0<1;1,0>:uw   {$14.src}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r5      null:0  0x0            0x02100500           {A@3,$4} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r6      null:0  0x0            0x02100500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r13.0<1>:d    r109.0<1;1,0>:d   6:w               {Compacted}
        sync.allrd                           ($1,$7,$8,$9,$12,$15)                
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    8192:w               {I@1}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    10224:w              
        sync.nop                             null                             {Compacted,$11.src}
        add (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    10240:w               {$10.src}
        sync.allrd                           ($0,$2,$3,$4,$13)                
        add (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    12272:w               {$14.src}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$4.dst}
        sync.allrd                           ($6,$14)                
        or (8|M0)                r21.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r17.0<1>:d    acc2.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted}
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {A@3,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r12:1   0x0            0x02000504           {A@2,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r21     r20:1   0x0            0x02000504           {A@2,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r22:1   0x0            0x02000504           {A@1,$0} // wr:1+1, rd:0; store.slm.d32.a32
L16960:
        join (8|M0)                          L20120                                
L16976:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L20120                  L20120                
L17008:
(W)     mul (8|M0)               acc0.0<1>:ud  r96.0<1;1,0>:ud   0x83E1:uw             
        mach (8|M0)              r2.0<1>:ud    r96.0<1;1,0>:ud   0x3E0F83E1:ud              {AccWrEn,$10.src}
        sync.nop                             null                             {Compacted,$4.src}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    3:w               {I@1}
        shl (8|M0)               r5.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted}
        mad (8|M0)               r110.0<1>:w   r97.0<1;0>:w      r3.0<4;2>:w       -33:w               {I@2}
        and (8|M0)               r111.0<1>:d   r5.0<1;1,0>:d     0xFFC0:uw              {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r110.0<1;1,0>:w   0:w               {I@2}
(f1.1)  goto (8|M0)                          L19568                  L19568                
L17136:
        cmp (8|M0)    (eq)f1.0   null<1>:w     r110.0<1;1,0>:w   32:w              
(f1.0)  goto (8|M0)                          L18912                  L18912                
L17168:
        shl (8|M0)               r2.0<1>:w     r110.0<1;1,0>:w   1:w              
        sync.allrd                           ($0,$3,$4,$10,$14,$15)                
(W)     mov (1|M0)               r24.0<1>:f    -qnan(0x3FFFFF):f                               {$9.src}
        mov (8|M0)               r3.0<1>:d     r2.0<1;1,0>:uw                   {I@1}
        add (8|M0)               r42.0<1>:d    r111.0<1;1,0>:d   r2.0<1;1,0>:uw  
        shl (8|M0)               r5.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r105.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r43.0<1>:d    r42.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r86.3<0;0>:ud     r6.0<1>:ud       {I@3}
        addc (8|M0)              r9.0<1>:ud    r7.0<1;1,0>:ud    0xFFFFFFF8:ud              {AccWrEn,I@3}
        shl (8|M0)               r45.0<1>:w    r87.0<1;1,0>:w    2:w              
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r106.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$12.src}
        add3 (8|M0)              r27.0<1>:ud   r13.0<1;0>:ud     r8.0<1;0>:ud      r24.0<0>:ud      {A@1}
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r15.0<1>:ud   acc0.0<1;0>:ud    r86.4<0;0>:ud     r6.0<1>:ud       {$1.src}
        sync.allrd                           ($1,$7,$9,$12)                
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        sync.nop                             null                             {Compacted,$2.src}
        mov (8|M0)               r30.1<2>:ud   r27.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.allrd                           ($11,$13)                
        addc (8|M0)              r21.0<1>:ud   r107.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,$6.src}
        add3 (8|M0)              r28.0<1>:ud   r20.0<1;0>:ud     r15.0<1;0>:ud     r24.0<0>:ud      {I@2}
        add3 (8|M0)              r22.0<1>:ud   acc0.0<1;0>:ud    r86.5<0;0>:ud     r6.0<1>:ud      
        addc (8|M0)              r23.0<1>:ud   r21.0<1;1,0>:ud   0xFFFFFFF8:ud              {AccWrEn,I@3}
        mov (8|M0)               r30.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r32.1<2>:ud   r28.0<1;1,0>:ud                  {I@5}
        add3 (8|M0)              r29.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r24.0<0>:ud      {I@5}
        mov (8|M0)               r32.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r34.1<2>:ud   r29.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r34.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (8|M0)          r36      r30     null:0  0x0            0x04201580           {$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r38      r32     null:0  0x0            0x04201580           {A@3,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        send.ugm (8|M0)          r40      r34     null:0  0x0            0x04201580           {A@1,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    2032:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r43.0<1;1,0>:d    2048:w              
        add (8|M0)               r47.0<1>:d    r43.0<1;1,0>:d    4080:w              
        add (8|M0)               r48.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r49.0<1>:d    r43.0<1;1,0>:d    6128:w              
        add (8|M0)               r50.0<1>:d    r43.0<1;1,0>:d    6144:w              
        or (8|M0)                r44.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r46.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r47.0<1>:d    r47.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r48.0<1>:d    r48.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        or (8|M0)                r50.0<1>:d    r50.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@6}
        send.slm (8|M0)          r51      r44     null:0  0x0            0x02100500           {A@6,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r52      r46     null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r53      r47     null:0  0x0            0x02100500           {A@4,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r54      r48     null:0  0x0            0x02100500           {A@3,$9} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r55      r49     null:0  0x0            0x02100500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r56      r50     null:0  0x0            0x02100500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r43.0<1;1,0>:d    -16:w               {Compacted}
        shl (8|M0)               r58.0<1>:d    r111.0<1;1,0>:d   2:w               {Compacted}
        or (8|M0)                r57.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                acc0.0<1>:d   r58.0<1;1,0>:d    r2.0<1;1,0>:uw   {Compacted,I@2}
        send.slm (8|M0)          r59      r57     null:0  0x0            0x02100500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc2.0<1>:d   r58.0<1;1,0>:d    -r2.0<1;1,0>:uw  {Compacted}
        shl (8|M0)               r75.0<1>:d    acc0.0<1;1,0>:d   4:w              
        shl (8|M0)               r76.0<1>:d    acc2.0<1;1,0>:d   4:w              
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8176:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    10224:w              
        sync.allrd                           ($1,$5,$6)                
        add (8|M0)               r81.0<1>:d    r76.0<1;1,0>:d    12272:w               {I@3}
        add (8|M0)               r5.0<1>:d     r76.0<1;1,0>:d    10224:w              
        or (8|M0)                r80.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r3.0<1>:d     acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r81.0<1>:d    r81.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r5.0<1>:d     r5.0<1;1,0>:d     r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r8.0<1>:d     r43.0<1;1,0>:d    r45.0<1;1,0>:uw 
        add (8|M0)               acc0.0<1>:d   r75.0<1;1,0>:d    8192:w              
        add (8|M0)               acc2.0<1>:d   r75.0<1;1,0>:d    10240:w              
        add (8|M0)               r18.0<1>:d    r76.0<1;1,0>:d    12288:w              
        add (8|M0)               r20.0<1>:d    r76.0<1;1,0>:d    10240:w              
        or (8|M0)                r22.0<1>:d    acc0.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r45.0<1;1,0>:uw 
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r45.0<1;1,0>:uw  {I@4}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               r60.0<1>:f    r51.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r61.0<1>:f    r51.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r62.0<1>:f    r52.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r63.0<1>:f    r52.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r64.0<1>:f    r53.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r65.0<1>:f    r54.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,$9.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r66.0<1>:f    r55.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r67.0<1>:f    r55.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    r56.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               r69.0<1>:f    r56.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        add (8|M0)               r71.0<1>:f    r61.0<1;1,0>:f    r62.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               r72.0<1>:f    r63.0<1;1,0>:f    -r60.0<1;1,0>:f  {Compacted,F@7}
        add (8|M0)               acc3.0<1>:f   r64.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,A@3}
        add (8|M0)               r67.0<1>:f    r67.0<1;1,0>:f    r68.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r74.0<1>:f    r69.0<1;1,0>:f    -r66.0<1;1,0>:f  {Compacted,F@5}
        add (8|M0)               acc1.0<1>:f   r59.0<1;1,0>:f    acc3.0<1;1,0>:f  {$4.dst}
        add (8|M0)               acc3.0<1>:f   r59.0<1;1,0>:f    -acc3.0<1;1,0>:f
        add (8|M0)               acc2.0<1>:f   r71.0<1;1,0>:f    r67.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    -r74.0<1;1,0>:f  {Compacted,F@4}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc1.0<1;1,0>:f 
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   -acc2.0<1;1,0>:f
        add (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r2.0<1>:f     acc3.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r80     r6:1    0x0            0x02000504           {A@4,$10} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r81     r78:1   0x0            0x02000504           {A@3,$5} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r3      r7:1    0x0            0x02000504           {A@2,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r5      r2:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:f   r67.0<1;1,0>:f    -r71.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   -acc0.0<1;1,0>:f
        add (8|M0)               acc1.0<1>:f   r72.0<1;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {$13} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     -acc0.0<1;1,0>:f
        add (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:f    acc1.0<1;1,0>:f   -acc3.0<1;1,0>:f
        add (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   -acc0.0<1;1,0>:f
        send.slm (8|M0)          null     r22     r21:1   0x0            0x02000504           {A@4,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r16:1   0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r24:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L18912                  L20120                
L18912:
        join (8|M0)                          L19568                                
L18928:
        shl (8|M0)               r2.0<1>:d     r111.0<1;1,0>:d   4:w               {Compacted,$12.src}
        shl (8|M0)               r5.0<1>:w     r87.0<1;1,0>:w    2:w              
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     3056:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     7152:w              
        shl (8|M0)               r7.0<1>:w     r1.0<1;1,0>:w     2:w               {$11.src}
        or (8|M0)                r3.0<1>:d     acc0.0<1;1,0>:d   r5.0<1;1,0>:uw   {I@4}
        sync.nop                             null                             {Compacted,$10.src}
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r5.0<1;1,0>:uw   {$14.src}
        send.slm (8|M0)          r8       r3      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r9       r6      null:0  0x0            0x02100500           {A@1,$7} // wr:1+0, rd:1; load.slm.d32.a32
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     5104:w              
        mov (8|M0)               r10.0<1>:d    r7.0<1;1,0>:uw                  
        sync.allrd                           ($0,$7)                
        or (8|M0)                r11.0<1>:d    acc0.0<1;1,0>:d   r5.0<1;1,0>:uw   {$11.src}
        sync.allrd                           ($1,$8,$12)                
        bfn.0xFE (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r10.0<1;0>:ud     r84.6<0>:ud      {I@2} // s0|s1|s2
        send.slm (8|M0)          r14      r11     null:0  0x0            0x02100500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r13      r12     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r17.0<1>:d    r111.0<1;1,0>:d   6:w               {Compacted,$4.src}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r9.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     -r8.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc2.0<1>:d   r17.0<1;1,0>:d    9200:w               {I@1}
        sync.allrd                           ($2,$3,$13,$14,$15)                
        add (8|M0)               r20.0<1>:d    r17.0<1;1,0>:d    11248:w               {$9.src}
        sync.nop                             null                             {Compacted,$4.src}
        add (8|M0)               r21.0<1>:d    r17.0<1;1,0>:d    9216:w               {$6.src}
        add (8|M0)               r22.0<1>:d    r17.0<1;1,0>:d    11264:w              
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   0xBF3504F3:f              
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   0xBF3504F3:f              
        sync.allrd                           ($9,$11)                
        or (8|M0)                r19.0<1>:d    acc2.0<1;1,0>:d   r5.0<1;1,0>:uw   {$8.src}
        or (8|M0)                r20.0<1>:d    r20.0<1;1,0>:d    r5.0<1;1,0>:uw   {I@4}
        or (8|M0)                r21.0<1>:d    r21.0<1;1,0>:d    r5.0<1;1,0>:uw   {I@4}
        or (8|M0)                r22.0<1>:d    r22.0<1;1,0>:d    r5.0<1;1,0>:uw   {I@4}
        add (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   -r14.0<1;1,0>:f  {Compacted,$8.dst}
        add (8|M0)               r25.0<1>:f    acc0.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted,$9.dst}
        add (8|M0)               r16.0<1>:f    r13.0<1;1,0>:f    -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r19     r23:1   0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r20     r16:1   0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          null     r21     r24:1   0x0            0x02000504           {$4} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          null     r22     r25:1   0x0            0x02000504           {$10} // wr:1+1, rd:0; store.slm.d32.a32
        goto (8|M0)                          L19568                  L20120                
L19568:
        join (8|M0)                          L20120                                
L19584:
        shl (8|M0)               r2.0<1>:d     r111.0<1;1,0>:d   4:w               {Compacted,$12.src}
        shl (8|M0)               r3.0<1>:w     r87.0<1;1,0>:w    2:w               {$11.src}
        add (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     2048:w               {I@2}
        add (8|M0)               acc2.0<1>:d   r2.0<1;1,0>:d     4096:w              
        add (8|M0)               r7.0<1>:d     r2.0<1;1,0>:d     6144:w              
        or (8|M0)                r8.0<1>:d     r2.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r5.0<1>:d     acc0.0<1;1,0>:d   r3.0<1;1,0>:uw  
        sync.nop                             null                             {Compacted,$10.src}
        or (8|M0)                r6.0<1>:d     acc2.0<1;1,0>:d   r3.0<1;1,0>:uw   {$14.src}
        or (8|M0)                r7.0<1>:d     r7.0<1;1,0>:d     r3.0<1;1,0>:uw   {I@4}
        send.slm (8|M0)          r9       r8      null:0  0x0            0x02100500           {A@4,$5} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r10      r5      null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r11      r6      null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r12      r7      null:0  0x0            0x02100500           {A@1,$13} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r13.0<1>:d    r111.0<1;1,0>:d   6:w               {Compacted}
        sync.allrd                           ($1,$7,$8,$9,$12,$15)                
        add (8|M0)               r16.0<1>:d    r13.0<1;1,0>:d    8192:w               {I@1}
        add (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    10224:w              
        add (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    10240:w               {$11.src}
        sync.allrd                           ($0,$2,$3,$4,$13)                
        add (8|M0)               r19.0<1>:d    r13.0<1;1,0>:d    12272:w               {$14.src}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$11.dst}
        sync.allrd                           ($6,$11,$14)                
        or (8|M0)                r21.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        or (8|M0)                r17.0<1>:d    acc2.0<1;1,0>:d   r3.0<1;1,0>:uw  
        or (8|M0)                r18.0<1>:d    r18.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r11.0<1>:f    r9.0<1;1,0>:f     -r11.0<1;1,0>:f  {Compacted}
        or (8|M0)                r19.0<1>:d    r19.0<1;1,0>:d    r3.0<1;1,0>:uw   {I@4}
        add (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    -r10.0<1;1,0>:f  {Compacted}
        add (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   -acc1.0<1;1,0>:f
        send.slm (8|M0)          null     r17     r11:1   0x0            0x02000504           {A@3,$0} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r18     r12:1   0x0            0x02000504           {A@2,$1} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r21     r20:1   0x0            0x02000504           {A@2,$2} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r19     r22:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
L20120:
        join (8|M0)                          L20584                                
L20136:
        sync.allrd                           ($10,$12)                
(W)     send.slm (1|M0)          r2       r82     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r82.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L20584                  L20584                
L20264:
(W)     shl (1|M0)               r2.0<1>:d     r82.1<0;1,0>:d    13:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r82.1<0;1,0>:ud   19:w               {$7.src}
(W)     addc (1|M0)              r112.0<1>:ud  r2.0<0;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,I@2}
        sync.allrd                           ($3,$10,$14)                
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.src}
(W)     add3 (1|M0)              r86.6<1>:ud   r6.0<0;0>:ud      r3.0<0;0>:ud      r4.5<0>:ud       {I@1}
L20344:
        shl (8|M0)               r2.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r5.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     8192:w               {I@2}
        addc (8|M0)              r7.0<1>:ud    r112.0<0;1,0>:ud  r5.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.src}
        send.slm (8|M0)          r3       r2      null:0  0x0            0x02100500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32.a32
        shr (8|M0)               r6.0<1>:ud    r83.0<1;1,0>:ud   30:w              
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.0<1;1,0>:ud   0x700:uw             
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r86.6<0;0>:ud     r6.0<1>:ud       {I@3}
        sync.allrd                           ($0,$7,$11)                
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$9.dst}
        send.ugm (8|M0)          null     r10     r3:1    0x0            0x04000584           {A@1,$8} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.1) goto (8|M0)                          L20584                  L20584                
L20560:
        add (8|M0)               r83.0<1>:d    r83.0<1;1,0>:d    256:w               {Compacted}
(W)     jmpi                                 L20344                                
L20584:
        join (8|M0)                          L20600                                
L20600:
(W)     mov (8|M0)               r127.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20624:
(W)     mov (16|M0)              null<1>:ud    0xA734D08F:ud                             
(W)     mov (16|M0)              null<1>:ud    0xB1A42B74:ud                             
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
