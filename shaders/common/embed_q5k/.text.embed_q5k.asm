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
(W)     mov (2|M0)               r8.0<1>:ud    r4.4<1;1,0>:ud                   {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@2,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (8|M0)    (ge)f1.0   null<1>:ud    r7.0<0;1,0>:ud    r5.4<0;1,0>:ud   {$2.dst}
(~f1.0) cmp (8|M0)    (ge)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r5.2<0;1,0>:ud   {I@2}
(~f1.0) cmp (8|M0)    (eq)f1.0   null<1>:d     r5.3<0;1,0>:d     0:w              
(f1.0)  goto (8|M0)                          L2120                  L2120                
L424:
(W)     shr (1|M0)               r3.1<1>:ud    r5.2<0;1,0>:ud    8:w              
        shr (8|M0)               r11.0<1>:ud   r6.0<1;1,0>:ud    8:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r7.0<0;1,0>:ud    r3.2<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r10.0<1>:ud   r7.0<0;1,0>:ud    r3.1<0;1,0>:ud   {AccWrEn}
        shr (8|M0)               r22.0<1>:ud   r6.0<1;1,0>:ud    5:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        and (8|M0)               r23.0<1>:d    r22.0<1;1,0>:d    7:w               {Compacted,I@2}
        addc (8|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r23.0<1;1,0>:ud   0x4:uw              {I@2}
        add (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud  r10.0<0;1,0>:ud 
        mul (8|M0)               acc0.0<1>:ud  r12.0<1;1,0>:ud   0xB0:uw              {I@3}
        mach (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   0xB0:ud              {AccWrEn,Compacted}
        mul (8|M0)               acc2.0<1>:d   r13.0<1;1,0>:d    0xB0:uw              {I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r14.0<1>:d    r16.0<1;1,0>:d    acc2.0<1;1,0>:d  {I@3}
        addc (8|M0)              r18.0<1>:ud   r15.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r24.0<1>:d    r6.0<1;1,0>:d     31:w               {Compacted}
        add3 (8|M0)              r19.0<1>:ud   acc0.0<1;0>:ud    r14.0<1;0>:ud     r4.7<0>:ud       {I@3}
        addc (8|M0)              r25.0<1>:ud   r18.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud  r19.0<1;1,0>:ud  {I@3}
        addc (8|M0)              r27.0<1>:ud   r25.0<1;1,0>:ud   r23.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        mov (8|M0)               r20.1<2>:d    r19.0<1;1,0>:d                  
        add (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud  r26.0<1;1,0>:ud  {I@3}
        mov (8|M0)               r29.0<2>:d    r27.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r29.1<2>:d    r28.0<1;1,0>:d                   {I@2}
(f0.1)  goto (8|M0)                          L1120                  L1120                
L784:
        addc (8|M0)              r31.0<1>:ud   r27.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r43      r29     null:0  0x0            0x04100980           {A@3,$4} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r18.0<1;1,0>:ud   r23.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r28.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r37.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<2>:d    r31.0<1;1,0>:d                  
        add (8|M0)               r38.1<2>:ud   r37.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r38.0<2>:d    r36.0<1;1,0>:d                  
        send.ugm (8|M0)          r35      r33     null:0  0x0            0x04100980           {A@3,$5} // wr:2+0, rd:1; load.ugm.d8u32.a64
        send.ugm (8|M0)          r41      r38     null:0  0x0            0x04100980           {A@1,$6} // wr:2+0, rd:1; load.ugm.d8u32.a64
        shr (8|M0)               r42.0<2>:ub   r43.0<4;1,0>:ub   2:w               {$4.dst}
        and (8|M0)               r42.0<2>:b    r42.0<2;1,0>:b    48:w               {I@1}
        mov (8|M0)               r40.8<1>:w    r42.0<2;1,0>:b                   {I@1}
        and (8|M0)               r44.0<2>:b    r35.0<4;1,0>:b    15:w               {$5.dst}
        shr (8|M0)               r40.0<2>:ub   r41.0<4;1,0>:ub   2:w               {$6.dst}
        shr (8|M0)               r46.0<2>:ub   r35.0<4;1,0>:ub   4:w              
        and (8|M0)               r40.0<2>:b    r40.0<2;1,0>:b    48:w               {I@2}
        or (8|M0)                r7.16<2>:b    r46.0<2;1,0>:b    r40.8<1;1,0>:w   {I@2}
        mov (8|M0)               r8.8<1>:w     r40.0<2;1,0>:b                   {I@2}
        mov (8|M0)               r47.0<1>:b    r7.16<2;1,0>:b                   {I@2}
        or (8|M0)                r3.16<2>:b    r44.0<2;1,0>:b    r8.8<1;1,0>:w    {I@2}
        mov (8|M0)               r45.0<1>:b    r3.16<2;1,0>:b                   {I@1}
        goto (8|M0)                          L1120                  L1272                
L1120:
        join (8|M0)                          L1272                                
L1136:
        addc (8|M0)              r49.0<1>:ud   r27.0<1;1,0>:ud   0x4:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r48      r29     null:0  0x0            0x04100980           {$7} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r51.1<2>:ud   r50.0<1;1,0>:ud   r28.0<1;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r51.0<2>:d    r49.0<1;1,0>:d                  
        send.ugm (8|M0)          r53      r51     null:0  0x0            0x04100980           {A@1,$8} // wr:2+0, rd:1; load.ugm.d8u32.a64
        and (8|M0)               r42.16<2>:b   r48.0<4;1,0>:b    63:w               {$7.dst}
        mov (8|M0)               r45.0<1>:b    r42.16<2;1,0>:b                  {I@1}
        and (8|M0)               r44.16<2>:b   r53.0<4;1,0>:b    63:w               {$8.dst}
        mov (8|M0)               r47.0<1>:b    r44.16<2;1,0>:b                  {I@1}
L1272:
        join (8|M0)                          L2120                                
L1288:
        shl (8|M0)               r54.0<1>:d    r22.0<1;1,0>:d    4:w               {Compacted}
(W)     mov (1|M0)               r4.3<1>:d     96:w                              
        send.ugm (8|M0)          r70      r20     null:0  0x0            0x04100B80           {$9} // wr:2+0, rd:1; load.ugm.d16u32.a64
        bfn.0xF8 (8|M0)          r55.0<1>:ud   r54.0<1;0>:ud     r4.3<0;0>:ud      r24.0<1>:ud      {I@1} // s0&s1|s2
        and (8|M0)               r76.0<1>:d    r6.0<1;1,0>:d     32:w               {Compacted}
        addc (8|M0)              r56.0<1>:ud   r18.0<1;1,0>:ud   r55.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        cmp (8|M0)    (eq)f1.1   r84.0<1>:d    r76.0<1;1,0>:d    0:w               {I@2}
        add (8|M0)               r57.0<1>:ud   acc0.0<1;1,0>:ud  r19.0<1;1,0>:ud 
        addc (8|M0)              r58.0<1>:ud   r56.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r5.5<1>:d     16:w                              
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r63.0<1>:ud   r18.0<1;1,0>:ud   r24.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r60.1<2>:ud   r59.0<1;1,0>:ud   r57.0<1;1,0>:ud  {Compacted,I@2}
        add (8|M0)               r64.0<1>:ud   acc0.0<1;1,0>:ud  r19.0<1;1,0>:ud 
        addc (8|M0)              r65.0<1>:ud   r63.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r60.0<2>:d    r58.0<1;1,0>:d                  
        mov (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r71.0<1>:ud   r18.0<1;1,0>:ud   0x2:ud              {AccWrEn,Compacted}
        add (8|M0)               r67.1<2>:ud   r66.0<1;1,0>:ud   r64.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r67.0<2>:d    r65.0<1;1,0>:d                  
        send.ugm (8|M0)          r62      r60     null:0  0x0            0x04100980           {$10} // wr:2+0, rd:1; load.ugm.d8u32.a64
        send.ugm (8|M0)          r69      r67     null:0  0x0            0x04100980           {A@1,$11} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r96.0<4>:ub   r45.0<1;1,0>:ub                 
        add (8|M0)               r73.1<2>:ud   r72.0<1;1,0>:ud   r19.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r73.0<2>:d    r71.0<1;1,0>:d                  
        mov (8|M0)               r97.0<4>:ub   r47.0<1;1,0>:ub                 
        send.ugm (8|M0)          r75      r73     null:0  0x0            0x04100B80           {A@2,$12} // wr:2+0, rd:1; load.ugm.d16u32.a64
        shl (8|M0)               r88.0<1>:d    r6.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r80.0<1>:f    r96.0<4;1,0>:ub                  {Compacted}
        mov (8|M0)               r87.0<1>:f    r97.0<4;1,0>:ub                  {Compacted,I@2}
        shr (8|M0)               r90.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r89.0<1>:ud   r88.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r3.2<1>:d     r5.2<0;1,0>:d     2:w              
(W)     shr (1|M0)               r5.6<1>:ud    r5.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r3.3<1>:d     0:w                              
        add3 (8|M0)              r91.0<1>:ud   acc0.0<1;0>:ud    r90.0<1;0>:ud     r5.1<0>:ud       {I@5}
        mov (8|M0)               r95.0<1>:uw   r70.0<2;1,0>:uw                  {$9.dst}
        mov (8|M0)               acc0.0<1>:f   r95.0<1;1,0>:hf                  {I@1}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r80.0<1;1,0>:f   {Compacted,F@3}
        and (8|M0)               r78.0<2>:b    r62.0<4;1,0>:b    15:w               {$10.dst}
        mov (8|M0)               r86.0<1>:d    r69.0<4;1,0>:ub                  {$11.dst}
        shr (8|M0)               r77.0<1>:ud   r62.0<4;1,0>:ub   4:w              
        mov (8|M0)               r82.0<1>:d    r78.0<2;1,0>:ub                  {I@3}
        shr (8|M0)               r86.0<1>:ud   r86.0<1;1,0>:ud   r23.0<1;1,0>:d   {I@3}
        bfn.0xD8 (8|M0)          acc2.0<1>:ud  r84.0<1;0>:ud     r82.0<1;0>:ud     r77.0<1>:ud      {I@2} // s0&s1|~s0&s2
        shl (8|M0)               r86.0<1>:d    r86.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r98.0<1>:uw   r75.0<2;1,0>:uw                  {$12.dst}
        bfn.0xEA (8|M0)          r82.0<1>:ud   acc2.0<1;0>:ud    r86.0<1;0>:ud     r5.5<0>:ud       {I@2} // s0|s1&s2
        mov (8|M0)               acc1.0<1>:f   r98.0<1;1,0>:hf                  {I@2}
        mov (8|M0)               r85.0<1>:f    r82.0<1;1,0>:ud                  {Compacted,I@1}
        mul (8|M0)               acc1.0<1>:f   r87.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@5}
        mad (8|M0)               r83.0<1>:f    -acc1.0<1;0>:f    acc0.0<1;0>:f     r85.0<1>:f       {F@2}
L1976:
(W)     add (1|M0)               r3.3<1>:d     r3.3<0;1,0>:d     1:w               {Compacted}
        mov (8|M0)               r92.0<2>:d    r89.0<1;1,0>:d                   {$13.src}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.3<0;1,0>:ud    r5.3<0;1,0>:ud   {I@2}
        addc (8|M0)              r94.0<1>:ud   r89.0<1;1,0>:ud   r3.2<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        mov (8|M0)               r92.1<2>:d    r91.0<1;1,0>:d                  
        add3 (8|M0)              r91.0<1>:ud   acc0.0<1;0>:ud    r91.0<1;0>:ud     r5.6<0>:ud      
        send.ugm (8|M0)          null     r92     r83:1   0x0            0x04000584           {A@2,$13} // wr:2+1, rd:0; store.ugm.d32.a64
(~f0.0) goto (8|M0)                          L2120                  L2120                
L2088:
        mov (8|M0)               r89.0<1>:d    r94.0<1;1,0>:d                  
(W)     jmpi                                 L1976                                
L2120:
        join (8|M0)                          L2136                                
L2136:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2160:
(W)     mov (16|M0)              null<1>:ud    0x4D6CC32E:ud                             
(W)     mov (16|M0)              null<1>:ud    0xC8F1CB06:ud                             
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
