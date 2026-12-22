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
        shr (8|M0)               r6.0<1>:uw    r1.0<1;1,0>:uw    4:w              
        and (8|M0)               r8.0<1>:w     r1.0<1;1,0>:w     15:w              
        add (8|M0)               r7.0<1>:d     r3.0<0;1,0>:d     r6.0<1;1,0>:uw   {I@2}
        mov (8|M0)               r10.0<1>:d    r8.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r9.0<1>:d     r7.0<1;1,0>:d     4:w               {Compacted,I@2}
        or (8|M0)                r11.0<1>:d    r9.0<1;1,0>:d     r10.0<1;1,0>:d   {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r5.1<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L2152                  L2152                
L432:
(W)     shr (1|M0)               r3.1<1>:ud    r5.0<0;1,0>:ud    5:w              
(W)     mul (8|M0)               acc0.0<1>:d   r7.0<1;1,0>:d     r3.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r12.0<1>:d    r7.0<1;1,0>:d     r3.1<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.2<1>:d     r3.1<0;1,0>:d     2:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r3.1<0;1,0>:d     0:w              
        or (8|M0)                r13.0<1>:d    r12.0<1;1,0>:d    r10.0<1;1,0>:d   {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    3:w               {Compacted,I@1}
        shr (8|M0)               r15.0<1>:ud   r13.0<1;1,0>:ud   29:w              
        shl (8|M0)               r18.0<1>:d    r13.0<1;1,0>:d    1:w               {Compacted}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        shr (8|M0)               acc2.0<1>:ud  r13.0<1;1,0>:ud   31:w              
        add3 (8|M0)              r17.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r4.3<0>:ud       {I@4}
        addc (8|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add3 (8|M0)              r21.0<1>:ud   acc0.0<1;0>:ud    acc2.0<1;0>:ud    r4.5<0>:ud      
(W)     addc (1|M0)              r22.0<1>:ud   r4.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.3<1>:ud    r23.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L688                  L688                
L664:
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L688                  L2048                
L688:
        join (8|M0)                          L2048                                
L704:
(W)     mov (1|M0)               r3.4<1>:f     0x1010101:f                              
(W)     mov (1|M0)               r3.5<1>:d     0:w                              
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r3.6<1>:d     r22.0<0;1,0>:d                  
L760:
        mov (8|M0)               r25.0<2>:d    r16.0<1;1,0>:d                  
        mov (8|M0)               r25.1<2>:d    r17.0<1;1,0>:d                  
(W)     mov (1|M0)               r30.0<2>:d    r3.6<0;1,0>:d                    {I@3}
        send.ugm (8|M0)          r31      r25     null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r30.1<2>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r27.0<2>:d    r20.0<1;1,0>:d                  
(W)     send.ugm (1|M0)          r33      r30     null:0  0x0            0x0210C580           {A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        mov (8|M0)               r27.1<2>:d    r21.0<1;1,0>:d                  
(W)     mov (2|M0)               r68.0<1>:f    r4.0<1;1,0>:f                    {Compacted}
        send.ugm (8|M0)          r29      r27     null:0  0x0            0x04100B80           {A@1,$5} // wr:2+0, rd:1; load.ugm.d16u32.a64
(W)     send.ugm (1|M0)          r67      r68     null:0  0x0            0x02108580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r69.0<1>:ud   r16.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r3.5<1>:d     r3.5<0;1,0>:d     1:w              
        add (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud  r17.0<1;1,0>:ud 
        addc (8|M0)              r75.0<1>:ud   r20.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r3.5<0;1,0>:ud    r3.1<0;1,0>:ud   {I@3}
        add (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud  r21.0<1;1,0>:ud 
(W)     addc (1|M0)              r78.0<1>:ud   r4.0<0;1,0>:ud    0x4:ud              {AccWrEn}
(W)     mov (1|M0)               r79.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r80.0<1>:ud   r3.6<0;1,0>:ud    0x20:ud              {AccWrEn}
(W)     add (1|M0)               r3.7<1>:ud    r79.0<0;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r81.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r3.3<1>:ud    r81.0<0;1,0>:ud   r3.3<0;1,0>:ud   {I@1}
        // Extract 2*q in each byte. Bias into 125..131 without carry, then flip the sign bit.
        shl (8|M0) r40.0<1>:ud r31.0<1;1,0>:ud 1:w {$3.dst}
        shr (8|M0) r41.0<1>:ud r31.0<1;1,0>:ud 1:w
        shr (8|M0) r42.0<1>:ud r31.0<1;1,0>:ud 3:w
        shr (8|M0) r43.0<1>:ud r31.0<1;1,0>:ud 5:w
        shl (8|M0) r44.0<1>:ud r32.0<1;1,0>:ud 1:w
        shr (8|M0) r45.0<1>:ud r32.0<1;1,0>:ud 1:w
        shr (8|M0) r46.0<1>:ud r32.0<1;1,0>:ud 3:w
        shr (8|M0) r47.0<1>:ud r32.0<1;1,0>:ud 5:w
        sync.nop null {I@1}
        and (8|M0) r40.0<1>:ud r40.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r41.0<1>:ud r41.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r42.0<1>:ud r42.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r43.0<1>:ud r43.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r44.0<1>:ud r44.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r46.0<1>:ud r46.0<1;1,0>:ud 0x06060606:ud
        and (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x06060606:ud
        sync.nop null {I@1}
        add (8|M0) r40.0<1>:ud r40.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r41.0<1>:ud r41.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r42.0<1>:ud r42.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r43.0<1>:ud r43.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r44.0<1>:ud r44.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r46.0<1>:ud r46.0<1;1,0>:ud 0x7d7d7d7d:ud
        add (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x7d7d7d7d:ud
        sync.nop null {I@1}
        xor (8|M0) r40.0<1>:ud r40.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r41.0<1>:ud r41.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r42.0<1>:ud r42.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r43.0<1>:ud r43.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r44.0<1>:ud r44.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r45.0<1>:ud r45.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r46.0<1>:ud r46.0<1;1,0>:ud 0x80808080:ud
        xor (8|M0) r47.0<1>:ud r47.0<1;1,0>:ud 0x80808080:ud
        sync.nop null {I@1}
        sync.nop null {$4.dst}
        dp4a (8|M0) acc0.0<1>:d 0:w r40.0<1;0>:d r33.0<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r41.0<1;0>:d r33.1<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r42.0<1;0>:d r33.2<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r43.0<1;0>:d r33.3<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r44.0<1;0>:d r33.4<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r45.0<1;0>:d r33.5<0>:d
        dp4a (8|M0) acc0.0<1>:d acc0.0<1;0>:d r46.0<1;0>:d r33.6<0>:d
        dp4a (8|M0) r64.0<1>:d acc0.0<1;0>:d r47.0<1;0>:d r33.7<0>:d
        mov (8|M0) r87.0<1>:uw r29.0<2;1,0>:uw {$5.dst}
        mov (8|M0) acc2.0<1>:f r87.0<1;1,0>:hf {I@1}
        mul (8|M0) acc2.0<1>:f acc2.0<1;1,0>:f 0.5:f {Compacted,F@1}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r67.0<0;1,0>:f   {Compacted,A@1}
        mov (8|M0)               r65.0<1>:f    r64.0<1;1,0>:d                   {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      acc0.0<1;0>:f     r65.0<1>:f       {Compacted,F@1}
(~f1.0) goto (8|M0)                          L2048                  L2048                
L1968:
(W)     mov (1|M0)               r4.0<2>:f     r78.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r3.7<0;1,0>:d                   
(W)     mov (1|M0)               r3.6<1>:d     r80.0<0;1,0>:d                  
        mov (8|M0)               r20.0<1>:f    r75.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:d    r69.0<1;1,0>:d                  
(W)     jmpi                                 L760                                
L2048:
        join (8|M0)                          L2152                                
L2064:
        shl (8|M0)               r82.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r83.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        addc (8|M0)              r84.0<1>:ud   r82.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted,A@2}
        mov (8|M0)               r88.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r85.1<2>:ud   r88.0<1;0>:ud     r83.0<1;0>:ud     r4.7<0>:ud       {I@1}
        mov (8|M0)               r85.0<2>:d    r84.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r85     r24:1   0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L2152:
        join (8|M0)                          L2168                                
L2168:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2192:
(W)     mov (16|M0)              null<1>:ud    0xDC765A20:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1A0B6D62:ud                             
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
