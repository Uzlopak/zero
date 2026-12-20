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
(W)     mov (8|M0)               r111.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x190:uw              {A@1}
        mov (8|M0)               r112.0<1>:d   r1.0<1;1,0>:uw                  
(~f0.0) goto (8|M0)                          L1104                  L1104                
L352:
(W)     mul (1|M0)               acc0.0<1>:ud  r111.6<0;1,0>:ud  0xA0:uw              {I@5}
(W)     shl (1|M0)               r5.5<1>:d     r5.0<0;1,0>:d     1:w               {Compacted,$2.dst}
(W)     mach (1|M0)              r3.0<1>:ud    r111.6<0;1,0>:ud  0xA0:ud              {AccWrEn,$1.dst}
(W)     shr (1|M0)               r6.0<1>:ud    r5.0<0;1,0>:ud    31:w              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r114.0<1>:ud  r5.5<0;1,0>:ud    0xFFFFFFFE:ud              {AccWrEn,I@4}
(W)     mov (1|M0)               r10.0<1>:f    0x3FFFFFFF:f                              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r113.3<1>:d   r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r113.4<1>:d   r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r113.5<1>:d   r4.2<0;1,0>:d                   
(W)     mov (1|M0)               r113.6<1>:d   r4.3<0;1,0>:d                   
(W)     mov (1|M0)               r113.1<1>:d   r3.0<0;1,0>:d                    {I@7}
(W)     mov (1|M0)               r113.0<1>:f   r2.0<0;1,0>:f                    {Compacted,I@7}
(W)     add3 (1|M0)              r113.2<1>:ud  r8.0<0;0>:ud      r6.0<0;0>:ud      r10.0<0>:ud      {A@2}
L560:
        addc (8|M0)              r2.0<1>:ud    r113.0<0;1,0>:ud  r112.0<1;1,0>:ud {AccWrEn,Compacted,F@1}
(W)     mov (1|M0)               r8.0<1>:f     -qnan(0x3FFFFF):f                               {I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r2.0<1;1,0>:ud    0xC8:uw              {I@1}
        add (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud  r113.1<0;1,0>:ud
(W)     mov (1|M0)               r9.0<1>:f     2.8026e-43:f                              
        addc (8|M0)              r6.0<1>:ud    r2.0<1;1,0>:ud    0xFFFFFF38:ud              {AccWrEn}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:d     r3.0<1;1,0>:d     0:w               {I@2}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r3.0<1;0>:ud      r8.0<0>:ud       {F@2}
        subb (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,F@1}
(W)     mov (1|M0)               r12.0<1>:hf   0.0:hf                             
(~f1.0) mov (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f                    {A@1}
        add3 (8|M0)              r13.0<1>:ud   -acc0.0<1;0>:ud   r12.0<0;0>:uw     -r3.0<1>:ud      {F@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.0<1;1,0>:ud   r5.0<0;1,0>:ud   {F@1}
(~f1.0) mov (8|M0)               r13.0<1>:f    r10.0<1;1,0>:f                   {I@2}
        subb (8|M0)              r14.0<1>:ud   r114.0<0;1,0>:ud  r11.0<1;1,0>:ud  {AccWrEn,Compacted}
        shl (8|M0)               r18.0<1>:d    r112.0<1;1,0>:d   2:w               {Compacted,$3.src}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:d     r13.0<1;1,0>:d    0:w               {F@1}
        add3 (8|M0)              r15.0<1>:ud   -acc0.0<1;0>:ud   r113.2<0;0>:ud    -r13.0<1>:ud    
        add (8|M0)               r112.0<1>:d   r112.0<1;1,0>:d   r5.2<0;1,0>:d    {Compacted}
(~f0.1) cmp (8|M0)    (lt)f0.1   null<1>:d     r13.0<1;1,0>:d    0:w              
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r112.0<1;1,0>:ud  0x190:uw              {I@2}
(~f0.1) mov (8|M0)               r11.0<1>:f    r14.0<1;1,0>:f                  
(~f0.1) mov (8|M0)               r13.0<1>:f    r15.0<1;1,0>:f                   {I@2}
        shl (8|M0)               r16.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,F@2}
        shr (8|M0)               r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        addc (8|M0)              r17.0<1>:ud   r16.0<1;1,0>:ud   r113.3<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    2:w               {Compacted,F@1}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r113.5<0;1,0>:ud  r18.0<1;1,0>:ud  {AccWrEn,Compacted}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r22.1<2>:ud   r19.0<1;0>:ud     r13.0<1;0>:ud     r113.4<0>:ud     {I@2}
        mov (8|M0)               r22.0<2>:d    r17.0<1;1,0>:d                  
        add (8|M0)               r24.1<2>:ud   r21.0<1;1,0>:ud   r113.6<0;1,0>:ud {I@3}
        mov (8|M0)               r24.0<2>:d    r20.0<1;1,0>:d                  
        send.ugm (8|M0)          r26      r22     null:0  0x0            0x04100580           {A@3,$4} // wr:2+0, rd:1; load.ugm.d32.a64
        send.ugm (8|M0)          r27      r24     null:0  0x0            0x04100580           {A@1,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$4.dst}
        send.slm (8|M0)          null     r18     r26:1   0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
(f0.0)  goto.b (8|M0)                        L1104                  L560                
L1104:
        join (8|M0)                          L1120                                
L1120:
(W)     send.slm (1|M0)          r2       r111    null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$1.dst}
(W)     mov (2|M0)               r3.10<1>:ub   r111.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0xC8:uw             
(~f0.1) cmp (8|M0)    (ge)f0.1   null<1>:ud    r111.6<0;1,0>:ud  r5.1<0;1,0>:ud   {$2.dst}
(f0.1)  goto (8|M0)                          L3408                  L3408                
L1256:
(W)     mov (1|M0)               r113.7<1>:d   r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r114.1<1>:d   r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r114.2<1>:d   0:w                              
        mov (8|M0)               r115.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r116.0<1>:f   0.0:f                               {Compacted}
L1320:
        mad (8|M0)               r2.0<1>:d     r1.0<1;0>:uw      r114.2<0;0>:d     201:w               {I@1}
(W)     shl (1|M0)               r102.0<1>:d   r114.2<0;1,0>:d   2:w               {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     3:w               {Compacted,I@2}
        shr (8|M0)               r2.0<1>:ud    r2.0<1;1,0>:ud    29:w              
        addc (8|M0)              r6.0<1>:ud    r3.0<1;1,0>:ud    r113.7<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r103.0<1>:f   r102.0<0;1,0>:f                  {Compacted}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r2.0<1;0>:ud      r114.1<0>:ud     {I@2}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    0x648:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        mov (8|M0)               r9.1<2>:d     r7.0<1;1,0>:d                    {I@3}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r6.0<1;1,0>:ud    0xC90:ud              {AccWrEn,Compacted}
        send.ugm (8|M0)          r13      r9      null:0  0x0            0x04201580           {A@3,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r15.1<2>:ud   r11.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r8.0<1;1,0>:d                   
        addc (8|M0)              r18.0<1>:ud   r6.0<1;1,0>:ud    0x12D8:ud              {AccWrEn,$3.src}
        send.ugm (8|M0)          r19      r15     null:0  0x0            0x04201580           {A@2,$9} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r21.1<2>:ud   r17.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r21.0<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r24.0<1>:ud   r6.0<1;1,0>:ud    0x1920:ud              {AccWrEn}
        send.ugm (8|M0)          r25      r21     null:0  0x0            0x04201580           {A@2,$10} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r27.1<2>:ud   r23.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r29.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r27.0<2>:d    r18.0<1;1,0>:d                  
        addc (8|M0)              r30.0<1>:ud   r6.0<1;1,0>:ud    0x1F68:ud              {AccWrEn}
        send.ugm (8|M0)          r31      r27     null:0  0x0            0x04201580           {A@2,$11} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r33.1<2>:ud   r29.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r33.0<2>:d    r24.0<1;1,0>:d                  
        addc (8|M0)              r36.0<1>:ud   r6.0<1;1,0>:ud    0x25B0:ud              {AccWrEn}
        send.ugm (8|M0)          r37      r33     null:0  0x0            0x04201580           {A@2,$12} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r39.1<2>:ud   r35.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r39.0<2>:d    r30.0<1;1,0>:d                  
        addc (8|M0)              r42.0<1>:ud   r6.0<1;1,0>:ud    0x2BF8:ud              {AccWrEn}
        send.ugm (8|M0)          r43      r39     null:0  0x0            0x04201580           {A@2,$13} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r45.1<2>:ud   r41.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r47.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r45.0<2>:d    r36.0<1;1,0>:d                  
        addc (8|M0)              r48.0<1>:ud   r6.0<1;1,0>:ud    0x3240:ud              {AccWrEn}
        send.ugm (8|M0)          r49      r45     null:0  0x0            0x04201580           {A@2,$14} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r51.1<2>:ud   r47.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r53.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r51.0<2>:d    r42.0<1;1,0>:d                  
        addc (8|M0)              r54.0<1>:ud   r6.0<1;1,0>:ud    0x3888:ud              {AccWrEn}
        send.ugm (8|M0)          r55      r51     null:0  0x0            0x04201580           {A@2,$15} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r57.1<2>:ud   r53.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r59.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r57.0<2>:d    r48.0<1;1,0>:d                  
        addc (8|M0)              r60.0<1>:ud   r6.0<1;1,0>:ud    0x3ED0:ud              {AccWrEn}
        send.ugm (8|M0)          r61      r57     null:0  0x0            0x04201580           {A@2,$0} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r63.1<2>:ud   r59.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r65.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r63.0<2>:d    r54.0<1;1,0>:d                  
        addc (8|M0)              r66.0<1>:ud   r6.0<1;1,0>:ud    0x4518:ud              {AccWrEn}
        send.ugm (8|M0)          r67      r63     null:0  0x0            0x04201580           {A@2,$1} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r69.1<2>:ud   r65.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r71.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r69.0<2>:d    r60.0<1;1,0>:d                  
        addc (8|M0)              r72.0<1>:ud   r6.0<1;1,0>:ud    0x4B60:ud              {AccWrEn}
        send.ugm (8|M0)          r73      r69     null:0  0x0            0x04201580           {A@2,$2} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r75.1<2>:ud   r71.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r77.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r75.0<2>:d    r66.0<1;1,0>:d                  
        addc (8|M0)              r78.0<1>:ud   r6.0<1;1,0>:ud    0x51A8:ud              {AccWrEn}
        send.ugm (8|M0)          r79      r75     null:0  0x0            0x04201580           {A@2,$3} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r81.1<2>:ud   r77.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r83.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r81.0<2>:d    r72.0<1;1,0>:d                  
        addc (8|M0)              r84.0<1>:ud   r6.0<1;1,0>:ud    0x57F0:ud              {AccWrEn}
        send.ugm (8|M0)          r85      r81     null:0  0x0            0x04201580           {A@2,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r87.1<2>:ud   r83.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r89.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r87.0<2>:d    r78.0<1;1,0>:d                  
        addc (8|M0)              r90.0<1>:ud   r6.0<1;1,0>:ud    0x5E38:ud              {AccWrEn}
        send.ugm (8|M0)          r91      r87     null:0  0x0            0x04201580           {A@2,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
        add (8|M0)               r93.1<2>:ud   r89.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted}
        mov (8|M0)               r95.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r93.0<2>:d    r84.0<1;1,0>:d                  
        add (8|M0)               r98.1<2>:ud   r95.0<1;1,0>:ud   r7.0<1;1,0>:ud   {Compacted,I@2}
        send.ugm (8|M0)          r96      r93     null:0  0x0            0x04201580           {A@2,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
        mov (8|M0)               r98.0<2>:d    r90.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          r104     r103    null:0  0x0            0x0210C500           {$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
        send.ugm (8|M0)          r100     r98     null:0  0x0            0x04201580           {A@1,$8} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     or (1|M0)                r12.0<1>:d    r102.0<0;1,0>:d   32:w               {Compacted}
(W)     or (1|M0)                r40.0<1>:d    r114.2<0;1,0>:d   15:w               {Compacted,$13.src}
(W)     send.slm (1|M0)          r15      r12     null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r40.0<0;1,0>:ud   0x18F:uw              {I@1}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r104.0<0;1,0>:f   r13.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc1.0<1>:f   r104.0<0;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r104.1<0;1,0>:f   r19.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r104.1<0;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   acc0.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   r115.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mul (8|M0)               r2.0<1>:f     r104.2<0;1,0>:f   r25.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r3.0<1>:f     r104.2<0;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r104.3<0;1,0>:f   r31.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   r104.3<0;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@6}
        mul (8|M0)               r10.0<1>:f    r104.4<0;1,0>:f   r37.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               r11.0<1>:f    r104.4<0;1,0>:f   r38.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r104.5<0;1,0>:f   r43.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc3.0<1>:f   r104.5<0;1,0>:f   r44.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r18.0<1>:f    r104.6<0;1,0>:f   r49.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r19.0<1>:f    r104.6<0;1,0>:f   r50.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r104.7<0;1,0>:f   r55.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc3.0<1>:f   r104.7<0;1,0>:f   r56.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r19.0<1;1,0>:f   {Compacted,F@6}
        sync.nop                             null                             {Compacted,$9.dst}
        mul (8|M0)               r24.0<1>:f    r15.0<0;1,0>:f    r61.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r25.0<1>:f    r15.0<0;1,0>:f    r62.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r15.1<0;1,0>:f    r67.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               acc3.0<1>:f   r15.1<0;1,0>:f    r68.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r30.0<1>:f    r15.2<0;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r31.0<1>:f    r15.2<0;1,0>:f    r74.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r15.3<0;1,0>:f    r79.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               acc3.0<1>:f   r15.3<0;1,0>:f    r80.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r36.0<1>:f    r15.4<0;1,0>:f    r85.0<1;1,0>:f   {Compacted,$4.dst}
        mul (8|M0)               r37.0<1>:f    r15.4<0;1,0>:f    r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r15.5<0;1,0>:f    r91.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc3.0<1>:f   r15.5<0;1,0>:f    r92.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r36.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r37.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r43.0<1>:f    r15.6<0;1,0>:f    r96.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r44.0<1>:f    r15.6<0;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r15.7<0;1,0>:f    r100.0<1;1,0>:f  {Compacted,$8.dst}
        mul (8|M0)               acc3.0<1>:f   r15.7<0;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r43.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r44.0<1;1,0>:f   {Compacted,F@6}
        add (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               r115.0<1>:f   acc1.0<1;1,0>:f   acc3.0<1;1,0>:f 
(~f1.1) goto (8|M0)                          L3192                  L3192                
L3160:
(W)     add (1|M0)               r114.2<1>:d   r114.2<0;1,0>:d   16:w              
(W)     jmpi                                 L1320                                
L3192:
        join (8|M0)                          L3408                                
L3208:
(W)     mul (1|M0)               acc0.0<1>:ud  r111.6<0;1,0>:ud  0x324:uw              {A@1}
(W)     mach (1|M0)              r10.0<1>:ud   r111.6<0;1,0>:ud  0x324:ud              {AccWrEn}
        shl (8|M0)               r15.0<1>:w    r1.0<1;1,0>:w     2:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<1>:d    r15.0<1;1,0>:uw                  {I@2}
(W)     addc (1|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,I@2}
        mul (8|M0)               acc2.0<1>:f   r116.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
(W)     mov (1|M0)               r13.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r17.0<1>:ud   r11.0<0;1,0>:ud   r16.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        mul (8|M0)               acc3.0<1>:f   r115.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted}
(W)     add3 (1|M0)              r14.0<1>:ud   r13.0<0;0>:ud     r10.0<0;0>:ud     r4.7<0>:ud       {I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r6.0<1>:f     acc2.0<1;1,0>:f   acc3.0<1;1,0>:f 
        add (8|M0)               r19.1<2>:ud   r18.0<1;1,0>:ud   r14.0<0;1,0>:ud  {Compacted,I@1}
        mov (8|M0)               r19.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r19     r6:1    0x0            0x04000584           {A@1,$7} // wr:2+1, rd:0; store.ugm.d32.a64
L3408:
        join (8|M0)                          L3424                                
L3424:
(W)     mov (8|M0)               r127.0<1>:f   r111.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3448:
(W)     mov (16|M0)              null<1>:ud    0x2BA12A8C:ud                             
(W)     mov (16|M0)              null<1>:ud    0x1CB5581E:ud                             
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
