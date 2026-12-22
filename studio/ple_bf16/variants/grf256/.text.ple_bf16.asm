// The shipped two-row kernel compiled with 256 GRF per thread (fewer threads, more registers); compiled from the shipped .cl, not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r3.1<0;1,0>:d     5:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r3.8<0;1,0>:ub    1:w              
(W)     add (1|M0)               r2.3<1>:d     r2.1<0;1,0>:d     r2.2<0;1,0>:d    {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.3<0;1,0>:ud    r1.7<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L2224                  L2224                
L184:
(W)     add (1|M0)               r2.4<1>:d     r1.7<0;1,0>:d     -1:w              
(W)     or (1|M0)                r4.6<1>:d     r2.3<0;1,0>:d     1:w              
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     shr (1|M0)               r7.6<1>:ud    r1.6<0;1,0>:ud    6:w              
(W)     sel (1|M0)    (lt)f0.0   r2.5<1>:ud    r2.3<0;1,0>:ud    r2.4<0;1,0>:ud   {I@4}
(W)     sel (1|M0)    (lt)f0.0   r4.7<1>:ud    r4.6<0;1,0>:ud    r2.4<0;1,0>:ud   {I@4}
        shl (8|M0)               r14.0<1>:w    r4.0<1;1,0>:w     1:w               {I@4}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r7.6<0;1,0>:d     0:w               {I@4}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.5<0;1,0>:ud    r1.12<0;1,0>:uw  {I@4}
        mov (8|M0)               r15.0<1>:d    r14.0<1;1,0>:uw                  {I@3}
(W)     mach (1|M0)              r6.0<1>:ud    r2.5<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
        shl (8|M0)               r16.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.4<1>:d     r6.0<0;1,0>:d     1:w               {Compacted,I@3}
        shr (8|M0)               r15.0<1>:ud   r15.0<1;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.6<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,I@3}
(W)     shr (1|M0)               r2.7<1>:ud    r5.0<0;1,0>:ud    31:w              
(W)     addc (1|M0)              r8.0<1>:ud    r2.6<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r7.0<1>:d     r4.4<0;1,0>:d     r2.7<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.7<0;1,0>:ud    r1.12<0;1,0>:uw 
(W)     mach (1|M0)              r11.0<1>:ud   r4.7<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn}
(W)     add3 (1|M0)              r4.5<1>:ud    r9.0<0;0>:ud      r7.0<0;0>:ud      r1.3<0>:ud       {I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r7.3<1>:d     r11.0<0;1,0>:d    1:w               {Compacted,I@3}
(W)     shl (1|M0)               r7.1<1>:d     r10.0<0;1,0>:d    1:w               {Compacted,I@2}
(W)     shr (1|M0)               r7.2<1>:ud    r10.0<0;1,0>:ud   31:w              
(W)     addc (1|M0)              r12.0<1>:ud   r7.1<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r7.4<1>:d     r7.3<0;1,0>:d     r7.2<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r1.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     add3 (1|M0)              r7.5<1>:ud    r13.0<0;0>:ud     r7.4<0;0>:ud      r1.3<0>:ud       {I@2}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r15.0<1;0>:ud     r1.1<0>:ud      
(~f0.1) goto (8|M0)                          L688                  L688                
L648:
        mov (8|M0)               r19.0<1>:ud   0x0:ud                             
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L688                  L1784                
L688:
        join (8|M0)                          L1784                                
L704:
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r9.4<1>:d     r12.0<0;1,0>:d                  
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted,I@4}
(W)     mov (1|M0)               r9.5<1>:d     r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r7.7<1>:d     0:w                              
L768:
(W)     mov (1|M0)               r8.2<2>:d     r9.5<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r8.3<2>:d     r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r8.4<2>:f     r9.4<0;1,0>:f                   
(W)     mov (1|M0)               r8.5<2>:f     r7.5<0;1,0>:f                   
        mov (8|M0)               r21.0<2>:d    r17.0<1;1,0>:d                  
        addc (8|M0)              r23.0<1>:ud   r17.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
(W)     mov (2|M0)               r37.0<1>:ud   r8.2<1;1,0>:ud                   {I@3}
        mov (8|M0)               r21.1<2>:d    r18.0<1;1,0>:d                  
(W)     mov (2|M0)               r63.0<1>:ud   r8.4<1;1,0>:ud                   {F@1}
(W)     add (1|M0)               r7.7<1>:d     r7.7<0;1,0>:d     1:w              
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     send.ugm (1|M0)          r44      r37     null:0  0x0            0x0240E580           {A@5,$1} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        send.ugm (8|M0)          r26      r21     null:0  0x0            0x04201580           {A@4,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     send.ugm (1|M0)          r65      r63     null:0  0x0            0x0240E580           {A@3,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a64
        addc (8|M0)              r25.0<1>:ud   r17.0<1;1,0>:ud   0x80:ud              {AccWrEn,Compacted}
        add (8|M0)               r28.1<2>:ud   r24.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r28.0<2>:d    r23.0<1;1,0>:d                  
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r7.7<0;1,0>:ud    r7.6<0;1,0>:ud  
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r35.0<1>:ud   r17.0<1;1,0>:ud   0xC0:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r30      r28     null:0  0x0            0x04201580           {A@4,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r33.1<2>:ud   r32.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r33.0<2>:d    r25.0<1;1,0>:d                  
        mov (8|M0)               r36.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r95.0<1>:ud   r9.5<0;1,0>:ud    0x80:ud              {AccWrEn}
        send.ugm (8|M0)          r38      r33     null:0  0x0            0x04201580           {A@3,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r40.1<2>:ud   r36.0<1;1,0>:ud   r18.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M0)               r40.0<2>:d    r35.0<1;1,0>:d                  
(W)     mov (1|M0)               r48.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r94.0<1>:ud   r9.4<0;1,0>:ud    0x80:ud              {AccWrEn}
(W)     mov (1|M0)               r94.1<1>:ud   r95.0<0;1,0>:ud                  {I@5}
        send.ugm (8|M0)          r42      r40     null:0  0x0            0x04201580           {A@4,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     add (1|M0)               r4.5<1>:ud    r48.0<0;1,0>:ud   r4.5<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r69.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r83.0<1>:ud   r17.0<1;1,0>:ud   0x100:ud              {AccWrEn,Compacted}
(W)     add (1|M0)               r7.5<1>:ud    r69.0<0;1,0>:ud   r7.5<0;1,0>:ud   {I@2}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r18.0<1;1,0>:ud 
        shl (8|M0)               r49.0<1>:d    r44.0<1;1,0>:d    16:w               {Compacted,$1.dst}
        and (8|M0)               r52.0<1>:d    r44.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r72.0<1>:d    r65.0<1;1,0>:d    16:w               {Compacted,$3.dst}
        and (8|M0)               r73.0<1>:d    r65.0<1;1,0>:d    -65536:d              
        shl (8|M0)               r53.0<1>:d    r45.0<1;1,0>:d    16:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (8|M0)               acc0.0<1>:f   r19.0<1;0>:f      r26.0<1;0>:f      r49.0<1>:f       {Compacted,I@5}
        shl (8|M0)               r76.0<1>:d    r66.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   r20.0<1;0>:f      r26.0<1;0>:f      r72.0<1>:f       {Compacted,I@4}
        and (8|M0)               r56.0<1>:d    r45.0<1;1,0>:d    -65536:d              
        and (8|M0)               r77.0<1>:d    r66.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r52.0<1>:f      
        shl (8|M0)               r57.0<1>:d    r46.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r27.0<1;0>:f      r73.0<1>:f       {I@6}
        shl (8|M0)               r80.0<1>:d    r67.0<1;1,0>:d    16:w               {Compacted}
        and (8|M0)               r60.0<1>:d    r46.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r53.0<1>:f       {I@7}
        and (8|M0)               r81.0<1>:d    r67.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r76.0<1>:f       {I@7}
        shl (8|M0)               r61.0<1>:d    r47.0<1;1,0>:d    16:w               {Compacted}
        shl (8|M0)               r84.0<1>:d    r68.0<1;1,0>:d    16:w               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r31.0<1;0>:f      r56.0<1>:f       {I@7}
        and (8|M0)               r64.0<1>:d    r47.0<1;1,0>:d    -65536:d              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r31.0<1;0>:f      r77.0<1>:f       {I@7}
        and (8|M0)               r85.0<1>:d    r68.0<1;1,0>:d    -65536:d              
        sync.nop                             null                             {Compacted,$5.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r38.0<1;0>:f      r57.0<1>:f       {I@7}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r80.0<1>:f       {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r39.0<1;0>:f      r60.0<1>:f       {I@6}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r81.0<1>:f       {I@5}
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r42.0<1;0>:f      r61.0<1>:f       {I@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r42.0<1;0>:f      r84.0<1>:f       {I@3}
        mad (8|M0)               r19.0<1>:f    acc0.0<1;0>:f     r43.0<1;0>:f      r64.0<1>:f       {I@2}
        mad (8|M0)               r20.0<1>:f    acc1.0<1;0>:f     r43.0<1;0>:f      r85.0<1>:f       {I@1}
(~f1.1) goto (8|M0)                          L1784                  L1784                
L1744:
(W)     mov (2|M0)               r9.4<1>:d     r94.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:f    r83.0<1;1,0>:f                   {Compacted}
(W)     jmpi                                 L768                                
L1784:
        join (8|M0)                          L2224                                
L1800:
(W)     mov (8|M0)               r86.0<1>:ud   0x0:ud                             
        mov (8|M0)               r86.0<1>:ud   r19.0<1;1,0>:ud                  {F@3}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r96.0<1>:ud   r86.4<1;1,0>:ud                  {I@2}
(W)     add (4|M0)               r87.0<1>:f    r86.0<1;1,0>:f    r96.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r8.6<1>:f     r87.0<0;1,0>:f    r87.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r8.7<1>:f     r87.1<0;1,0>:f    r87.3<0;1,0>:f  
(W)     add (1|M0)               r8.1<1>:f     r8.6<0;1,0>:f     r8.7<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L2000                  L2000                
L1944:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r88.0<1>:ud   r2.3<0;1,0>:d     2:w              
(W)     mov (1|M0)               r89.0<1>:f    r8.1<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r88     r89:1   a0.0        0x22008504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2000:
        join (8|M0)                          L2224                                
L2016:
(W)     mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:f    r20.0<1;1,0>:f                   {Compacted,I@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    r1.7<0;1,0>:ud  
(W)     mov (4|M0)               r97.0<1>:ud   r90.4<1;1,0>:ud                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     add (4|M0)               r91.0<1>:f    r90.0<1;1,0>:f    r97.0<1;1,0>:f   {I@2}
(W)     add (1|M0)               r9.2<1>:f     r91.0<0;1,0>:f    r91.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r9.3<1>:f     r91.1<0;1,0>:f    r91.3<0;1,0>:f  
(W)     add (1|M0)               r9.1<1>:f     r9.2<0;1,0>:f     r9.3<0;1,0>:f    {F@1}
(~f0.0) goto (8|M0)                          L2224                  L2224                
L2168:
(W)     mov (1|M0)               a0.0<1>:ud    r2.0<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r92.0<1>:ud   r4.6<0;1,0>:d     2:w              
(W)     mov (1|M0)               r93.0<1>:f    r9.1<0;1,0>:f                    {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r92     r93:1   a0.0        0x22008504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L2224:
        join (8|M0)                          L2240                                
L2240:
(W)     mov (8|M0)               r255.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2264:
(W)     mov (16|M0)              null<1>:ud    0x35C3C0F3:ud                             
(W)     mov (16|M0)              null<1>:ud    0x46637EDB:ud                             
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
