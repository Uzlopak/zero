// Stateless variant: ocloc compile of shaders/qwen4/speculation/mtp_join_m.cl with the default flags
// (-cl-intel-greater-than-4GB-buffer-required, 64-bit addressing), not hand-edited.
// Compare with the shipped stateful build (empty ze-options) for the send descriptors only.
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
(W)     mov (8|M0)               r74.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r74.6<0;1,0>:d    r5.4<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r2.0<1>:d     r74.6<0;1,0>:d    r5.2<0;1,0>:d    {$0.dst}
(W)     shl (1|M0)               r8.0<1>:d     r74.6<0;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r10.0<1>:d    r74.6<0;1,0>:d    3:w               {Compacted}
(W)     addc (1|M0)              r75.0<1>:ud   r3.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r24.0<1>:d    r74.1<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r8.0<0;1,0>:d     r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r9.0<1>:d     r8.0<0;1,0>:d     r5.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted,I@6}
(W)     mach (1|M0)              r11.0<1>:d    r10.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r74.1<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r12.0<1>:d    r74.1<0;1,0>:d    r5.2<0;1,0>:d   
        shl (8|M0)               r79.0<1>:d    r1.0<1;1,0>:uw    2:w              
(W)     addc (1|M0)              r13.0<1>:ud   r9.0<0;1,0>:ud    r12.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     shl (1|M0)               r20.0<1>:d    r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r15.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r76.0<1>:ud   r15.0<0;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r79.0<1;1,0>:ud   r5.2<0;1,0>:ud  
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r77.0<1>:ud   r20.0<0;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r16.0<1>:ud   r13.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r24.0<0;1,0>:d    r5.4<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r25.0<1>:d    r24.0<0;1,0>:d    r5.2<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r17.0<1>:d    r14.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     addc (1|M0)              r26.0<1>:ud   r11.0<0;1,0>:ud   r25.0<0;1,0>:ud  {AccWrEn,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r28.0<1>:d    r26.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     shr (1|M0)               r29.0<1>:ud   r26.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r30.0<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     addc (1|M0)              r78.0<1>:ud   r28.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     shr (1|M0)               r22.0<1>:ud   r12.0<0;1,0>:ud   30:w              
(W)     or (1|M0)                r18.0<1>:d    r17.0<0;1,0>:d    r16.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r31.0<1>:d    r30.0<0;1,0>:d    r29.0<0;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               r32.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r5.4<1>:ud    r7.0<0;0>:ud      r6.0<0;0>:ud      r4.1<0>:ud      
(W)     add3 (1|M0)              r5.6<1>:ud    r23.0<0;0>:ud     r22.0<0;0>:ud     r4.7<0>:ud       {I@5}
(W)     add3 (1|M0)              r5.5<1>:ud    r19.0<0;0>:ud     r18.0<0;0>:ud     r4.3<0>:ud       {I@5}
(W)     add3 (1|M0)              r5.7<1>:ud    r32.0<0;0>:ud     r31.0<0;0>:ud     r5.1<0>:ud       {I@4}
(f0.0)  goto (8|M0)                          L872                  L872                
L832:
        mov (8|M0)               r80.0<1>:ud   0x0:ud                             
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        goto (8|M0)                          L872                  L2288                
L872:
        join (8|M0)                          L2288                                
L888:
        mov (8|M0)               r82.0<1>:d    r79.0<1;1,0>:d                  
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r88.0<1>:ud   0x0:ud                             
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
L992:
        shl (8|M0)               r2.0<1>:d     r82.0<1;1,0>:d    2:w               {Compacted,I@4}
        shr (8|M0)               r8.0<1>:ud    r82.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r83.0<1>:d    r82.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r6.0<1;0>:ud      r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r5.5<0;0>:ud      r8.0<1>:ud      
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r15.1<2>:ud   r12.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r15.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r18      r13     null:0  0x0            0x04403580           {A@3,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r22      r15     null:0  0x0            0x04403580           {A@1,$4} // wr:2+0, rd:4; load.ugm.d32x4.a64
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        sync.nop                             null                             {Compacted,$3.dst}
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$4.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L2224                  L2224                
L1296:
        shl (8|M0)               r2.0<1>:d     r83.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r83.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r92.0<1>:d    r82.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r6.0<1;0>:ud      r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r5.5<0;0>:ud      r8.0<1>:ud      
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r15.1<2>:ud   r12.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r15.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r18      r13     null:0  0x0            0x04403580           {A@3,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r22      r15     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r92.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$5.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$6.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L2224                  L2224                
L1592:
        shl (8|M0)               r2.0<1>:d     r92.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r92.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r93.0<1>:d    r82.0<1;1,0>:d    1536:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r6.0<1;0>:ud      r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r5.5<0;0>:ud      r8.0<1>:ud      
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r15.1<2>:ud   r12.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r15.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r18      r13     null:0  0x0            0x04403580           {A@3,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r22      r15     null:0  0x0            0x04403580           {A@1,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r93.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$7.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$8.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f1.1) goto (8|M0)                          L2224                  L2224                
L1888:
        shl (8|M0)               r2.0<1>:d     r93.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r93.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r94.0<1>:d    r82.0<1;1,0>:d    2048:w              
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r6.0<1;0>:ud      r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r5.5<0;0>:ud      r8.0<1>:ud      
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        mov (8|M0)               r15.1<2>:ud   r12.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r15.0<2>:d    r7.0<1;1,0>:d                   
        send.ugm (8|M0)          r18      r13     null:0  0x0            0x04403580           {A@3,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r22      r15     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r94.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        mad (8|M0)               r85.0<1>:f    r85.0<1;0>:f      r18.0<1;0>:f      r18.0<1>:f       {Compacted,$9.dst}
        mad (8|M0)               r84.0<1>:f    r84.0<1;0>:f      r19.0<1;0>:f      r19.0<1>:f       {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      r20.0<1;0>:f      r20.0<1>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r86.0<1;0>:f      r21.0<1;0>:f      r21.0<1>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      r22.0<1;0>:f      r22.0<1>:f       {Compacted,$10.dst}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      r23.0<1;0>:f      r23.0<1>:f       {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      r24.0<1;0>:f      r24.0<1>:f       {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      r25.0<1;0>:f      r25.0<1>:f       {Compacted}
(~f1.0) goto (8|M0)                          L2224                  L2224                
L2192:
        mov (8|M0)               r82.0<1>:d    r94.0<1;1,0>:d                  
(W)     jmpi                                 L992                                
L2224:
        join (8|M0)                          L2288                                
L2240:
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    r84.0<1;1,0>:f   {Compacted,F@7}
        add (8|M0)               acc1.0<1>:f   r89.0<1;1,0>:f    r88.0<1;1,0>:f   {Compacted,F@4}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r87.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted,F@5}
        add (8|M0)               r81.0<1>:f    acc0.0<1;1,0>:f   r86.0<1;1,0>:f   {Compacted}
        add (8|M0)               r80.0<1>:f    acc1.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,F@6}
L2288:
        join (8|M0)                          L2304                                
L2304:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                             
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        mov (8|M0)               r2.0<1>:ud    r81.0<1;1,0>:ud                  {F@2}
        mov (8|M0)               r8.0<1>:ud    r80.0<1;1,0>:ud                  {F@1}
        mov (8|M0)               r12.0<1>:w    0x76543210:v                              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@3}
(W)     mov (4|M0)               r9.0<1>:ud    r8.4<1;1,0>:ud                   {I@3}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r12.0<1;1,0>:w    0:w               {I@3}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@3}
(W)     add (4|M0)               r10.0<1>:f    r8.0<1;1,0>:f     r9.0<1;1,0>:f    {I@2}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r7.1<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f    r10.2<0;1,0>:f   {Compacted,F@3}
(W)     add (1|M0)               r11.1<1>:f    r10.1<0;1,0>:f    r10.3<0;1,0>:f  
(W)     add (1|M0)               r95.0<1>:f    r7.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r96.0<1>:f    r11.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted,F@2}
(~f0.1) goto (8|M0)                          L2616                  L2616                
L2544:
(W)     shl (1|M0)               r2.0<1>:d     r74.8<0;1,0>:ub   2:w              
(W)     mov (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f                    {Compacted,I@1}
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     64:w               {Compacted}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          null     r3      r95:1   0x0            0x02008504           {$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     send.slm (1|M0)          null     r6      r96:1   0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L2616:
        join (8|M0)                          L2632                                
L2632:
(W)     send.slm (1|M0)          r2       r74     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$11.src}
(W)     mov (2|M0)               r3.10<1>:ub   r74.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L6464                  L6464                
L2736:
(W)     mov (1|M0)               r2.0<1>:ud    0x0:uw                             
(W)     mov (1|M0)               r3.0<1>:ud    0x40:uw                              {$14.src}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210C500           {A@2,$15} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r7       r3      null:0  0x0            0x0210C500           {A@1,$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r18.0<1>:ud   0x20:uw                             
(W)     mov (1|M0)               r19.0<1>:ud   0x60:uw                             
(W)     send.slm (1|M0)          r22      r18     null:0  0x0            0x0210C500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     send.slm (1|M0)          r23      r19     null:0  0x0            0x0210C500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r30.0<1>:f    r5.2<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r6.0<0;1,0>:f     0.0:f               {Compacted,$15.dst}
(W)     add (1|M0)               r9.0<1>:f     r7.0<0;1,0>:f     0.0:f               {Compacted,$0.dst}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r6.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r7.1<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r6.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r13.0<1>:f    r11.0<0;1,0>:f    r7.2<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r6.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r15.0<1>:f    r13.0<0;1,0>:f    r7.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r16.0<1>:f    r14.0<0;1,0>:f    r6.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r17.0<1>:f    r15.0<0;1,0>:f    r7.4<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r20.0<1>:f    r16.0<0;1,0>:f    r6.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r21.0<1>:f    r17.0<0;1,0>:f    r7.5<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r24.0<1>:f    r20.0<0;1,0>:f    r6.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r25.0<1>:f    r21.0<0;1,0>:f    r7.6<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r26.0<1>:f    r24.0<0;1,0>:f    r6.7<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r27.0<1>:f    r25.0<0;1,0>:f    r7.7<0;1,0>:f    {Compacted,F@2}
(W)     and (1|M0)    (eq)f0.0   r33.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
(W)     and (1|M0)    (eq)f0.1   r34.0<1>:d    r30.0<0;1,0>:d    2139095040:d              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     add (1|M0)               r28.0<1>:f    r26.0<0;1,0>:f    r22.0<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     add (1|M0)               r29.0<1>:f    r27.0<0;1,0>:f    r23.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r37.0<1>:ud   0x4F800000:ud                             
(W)     add (1|M0)               r31.0<1>:f    r28.0<0;1,0>:f    r22.1<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r32.0<1>:f    r29.0<0;1,0>:f    r23.1<0;1,0>:f   {Compacted,F@2}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r33.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r34.0<0;1,0>:ud   0x64000000:ud              {I@3}
(W&f0.0) sel (1|M0)              r40.0<1>:f    r37.0<0;1,0>:f    1.0:f               {I@3}
(W&f0.1) sel (1|M0)              r41.0<1>:f    r37.0<0;1,0>:f    1.0:f              
(W)     add (1|M0)               r35.0<1>:f    r31.0<0;1,0>:f    r22.2<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r36.0<1>:f    r32.0<0;1,0>:f    r23.2<0;1,0>:f   {Compacted,F@4}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@4}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r30.0<0;1,0>:d    8388607:d               {F@3}
(W)     add (1|M0)               r38.0<1>:f    r35.0<0;1,0>:f    r22.3<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r39.0<1>:f    r36.0<0;1,0>:f    r23.3<0;1,0>:f   {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r44.0<1>:f    r40.0<0;1,0>:f    0x2F800000:f              
(W&~f1.0) sel (1|M0)             r45.0<1>:f    r41.0<0;1,0>:f    0x2F800000:f              
(W)     add (1|M0)               r42.0<1>:f    r38.0<0;1,0>:f    r22.4<0;1,0>:f   {Compacted,F@4}
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r33.0<0;1,0>:d    0:w              
(W)     add (1|M0)               r43.0<1>:f    r39.0<0;1,0>:f    r23.4<0;1,0>:f   {Compacted,F@4}
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r34.0<0;1,0>:d    0:w              
(W)     mul (1|M0)               r48.0<1>:f    r30.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r49.0<1>:f    r30.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r46.0<1>:f    r42.0<0;1,0>:f    r22.5<0;1,0>:f   {Compacted,F@4}
(W)     add (1|M0)               r47.0<1>:f    r43.0<0;1,0>:f    r23.5<0;1,0>:f   {Compacted,F@4}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r52.0<1>:f    r48.0<0;1,0>:f                   {@4,$3}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r53.0<1>:f    r49.0<0;1,0>:f                   {@3,$4}
(W)     add (1|M0)               r50.0<1>:f    r46.0<0;1,0>:f    r22.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r51.0<1>:f    r47.0<0;1,0>:f    r23.6<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r54.0<1>:f    r50.0<0;1,0>:f    r22.7<0;1,0>:f   {Compacted,F@2}
(W)     add (1|M0)               r55.0<1>:f    r51.0<0;1,0>:f    r23.7<0;1,0>:f   {Compacted,F@2}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mul (1|M0)               r56.0<1>:f    r52.0<0;1,0>:f    r54.0<0;1,0>:f   {Compacted,F@2}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r54.0<0;1,0>:f    r30.0<0;1,0>:f   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mul (1|M0)               r57.0<1>:f    r53.0<0;1,0>:f    r55.0<0;1,0>:f   {Compacted,F@3}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r55.0<0;1,0>:f    r30.0<0;1,0>:f   {I@1}
(W)     mul (1|M0)               r58.0<1>:f    r56.0<0;1,0>:f    r44.0<0;1,0>:f   {Compacted,F@4}
(W)     mul (1|M0)               r59.0<1>:f    r57.0<0;1,0>:f    r45.0<0;1,0>:f   {Compacted,F@3}
(W&~f0.0) sel (1|M0)             r61.0<1>:f    r58.0<0;1,0>:f    1.0:f               {F@2}
(W&~f1.1) sel (1|M0)             r62.0<1>:f    r59.0<0;1,0>:f    1.0:f               {F@2}
(W)     shl (1|M0)               r60.0<1>:d    r5.2<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r63.0<1>:f    r61.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     add (1|M0)               r64.0<1>:f    r62.0<0;1,0>:f    r5.3<0;1,0>:f    {Compacted,F@2}
(W)     addc (1|M0)              r97.0<1>:ud   r78.0<0;1,0>:ud   r60.0<0;1,0>:ud  {AccWrEn,I@1}
(W)     math.rsqt (1|M0)         r75.1<1>:f    r63.0<0;1,0>:f                   {@2,$5}
(W)     shr (1|M0)               r65.0<1>:ud   r5.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.rsqt (1|M0)         r75.2<1>:f    r64.0<0;1,0>:f                   {$6}
(W)     mov (1|M0)               r66.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r75.4<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r75.5<1>:d    r4.5<0;1,0>:d                   
(W)     add3 (1|M0)              r75.3<1>:ud   r66.0<0;0>:ud     r5.7<0;0>:ud      r65.0<0>:ud      {I@3}
L3688:
        shl (8|M0)               r2.0<1>:d     r79.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r79.0<1;1,0>:ud   30:w              
        sync.allwr                           ($5,$6)                
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r98.0<1>:d    r79.0<1;1,0>:d    512:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r10.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r75.5<0>:ud      {I@3}
        send.ugm (8|M0)          r16      r13     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r26.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r32.0<1>:ud   r27.0<1;0>:ud     r5.7<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r37.1<2>:ud   r32.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r37.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r43.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r44.0<1>:ud   r42.0<1;0>:ud     r5.5<0;0>:ud      r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r44.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r39.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r97.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r98.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r75.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$8.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r37     r33:4   0x0            0x04003584           {A@1,$11} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$12} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$14} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f0.1) goto (8|M0)                          L6464                  L6464                
L4392:
        shl (8|M0)               r2.0<1>:d     r98.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r98.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r99.0<1>:d    r79.0<1;1,0>:d    1024:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r10.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r75.5<0>:ud      {I@3}
        send.ugm (8|M0)          r16      r13     null:0  0x0            0x04403580           {A@2,$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r26.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r32.0<1>:ud   r27.0<1;0>:ud     r5.7<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r37.1<2>:ud   r32.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r37.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r43.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r44.0<1>:ud   r42.0<1;0>:ud     r5.5<0;0>:ud      r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r44.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r39.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r97.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r99.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r75.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$14.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r37     r33:4   0x0            0x04003584           {A@1,$1} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$4} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f0.0) goto (8|M0)                          L6464                  L6464                
L5080:
        shl (8|M0)               r2.0<1>:d     r99.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r99.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r100.0<1>:d   r79.0<1;1,0>:d    1536:w               {Compacted}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r10.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r75.5<0>:ud      {I@3}
        send.ugm (8|M0)          r16      r13     null:0  0x0            0x04403580           {A@2,$5} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r26.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r32.0<1>:ud   r27.0<1;0>:ud     r5.7<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
        mov (8|M0)               r37.1<2>:ud   r32.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r37.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r43.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r44.0<1>:ud   r42.0<1;0>:ud     r5.5<0;0>:ud      r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r44.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r39.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r97.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r100.0<1;1,0>:ud  r5.2<0;1,0>:ud  
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r75.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r37     r33:4   0x0            0x04003584           {A@1,$9} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$11} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$12} // wr:2+4, rd:0; store.ugm.d32x4.a64
(~f1.1) goto (8|M0)                          L6464                  L6464                
L5768:
        shl (8|M0)               r2.0<1>:d     r100.0<1;1,0>:d   2:w               {Compacted}
        shr (8|M0)               r8.0<1>:ud    r100.0<1;1,0>:ud  30:w              
        addc (8|M0)              r3.0<1>:ud    r75.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r79.0<1>:d    r79.0<1;1,0>:d    2048:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r2.0<1;1,0>:ud    r75.4<0;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r11.0<1>:ud   r10.0<1;0>:ud     r5.4<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r13.1<2>:ud   r11.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r13.0<2>:d    r3.0<1;1,0>:d                   
        add3 (8|M0)              r20.1<2>:ud   r15.0<1;0>:ud     r8.0<1;0>:ud      r75.5<0>:ud      {I@3}
        send.ugm (8|M0)          r16      r13     null:0  0x0            0x04403580           {A@2,$13} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r20.0<2>:d    r12.0<1;1,0>:d                  
        addc (8|M0)              r26.0<1>:ud   r78.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (8|M0)          r22      r20     null:0  0x0            0x04403580           {A@2,$14} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r39.0<1>:ud   r76.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r32.0<1>:ud   r27.0<1;0>:ud     r5.7<0;0>:ud      r8.0<1>:ud       {I@2}
        mov (8|M0)               r42.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r37.1<2>:ud   r32.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r37.0<2>:d    r26.0<1;1,0>:d                  
        addc (8|M0)              r43.0<1>:ud   r77.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r44.0<1>:ud   r42.0<1;0>:ud     r5.5<0;0>:ud      r8.0<1>:ud       {I@4}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r47.1<2>:ud   r44.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r47.0<2>:d    r39.0<1;1,0>:d                  
        add3 (8|M0)              r49.0<1>:ud   acc0.0<1;0>:ud    r5.6<0;0>:ud      r8.0<1>:ud      
        addc (8|M0)              r60.0<1>:ud   r97.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r54.1<2>:ud   r49.0<1;1,0>:ud                  {I@2}
        mov (8|M0)               r54.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r79.0<1;1,0>:ud   r5.2<0;1,0>:ud  
        add3 (8|M0)              r67.0<1>:ud   acc0.0<1;0>:ud    r75.3<0;0>:ud     r8.0<1>:ud      
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r72.1<2>:ud   r67.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r72.0<2>:d    r60.0<1;1,0>:d                  
        mul (8|M0)               acc0.0<1>:f   r16.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted,$13.dst}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r19.0<1;1,0>:f    r75.1<0;1,0>:f   {Compacted}
        mul (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   r22.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   r23.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r24.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r36.0<1>:f    acc3.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r37     r33:4   0x0            0x04003584           {A@1,$7} // wr:2+4, rd:0; store.ugm.d32x4.a64
        send.ugm (8|M0)          r50      r47     null:0  0x0            0x04403580           {$15} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r56      r54     null:0  0x0            0x04403580           {$0} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r52.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r53.0<1;1,0>:f    r75.2<0;1,0>:f   {Compacted}
        mul (8|M0)               r68.0<1>:f    acc0.0<1;1,0>:f   r56.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r70.0<1>:f    acc2.0<1;1,0>:f   r58.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc3.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r72     r68:4   0x0            0x04003584           {A@1,$8} // wr:2+4, rd:0; store.ugm.d32x4.a64
(f1.0)  goto.b (8|M0)                        L6464                  L3688                
L6464:
        join (8|M0)                          L6480                                
L6480:
(W)     mov (8|M0)               r127.0<1>:f   r74.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6504:
(W)     mov (16|M0)              null<1>:ud    0x594B47B4:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD3DC4421:ud                             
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
