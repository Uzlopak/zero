// As ocloc compiled it without intel_reqd_sub_group_size: SIMD32 logical subgroups, 128 GRF. Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x60:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0xC0:uw              {I@1}
(W)     mov (8|M0)               r7.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x024844FD           {A@1,$0} // wr:1h+0, rd:4; oword aligned block read x8
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x80:uw              {$0.src}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$1} // wr:1h+0, rd:2; oword aligned block read x4
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r8       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r10      r127    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r68.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     cmp (16|M0)   (ne)f1.0   null<1>:d     r10.2<0;1,0>:d    1:w               {A@1}
(W)     cmp (16|M16)  (ne)f1.0   null<1>:d     r10.2<0;1,0>:d    1:w              
(W)     mov (1|M0)               r25.0<1>:d    r68.6<0;1,0>:d                   {I@4}
(f1.0)  goto (32|M0)                         L656                  L656                
L400:
(W)     mov (1|M0)               r10.7<1>:d    r9.4<0;1,0>:d                    {$2.dst}
(W)     mov (1|M0)               r10.6<1>:d    r9.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.dst}
(W)     addc (1|M0)              r3.0<1>:ud    r10.7<0;1,0>:ud   0xC00:ud              {AccWrEn,I@2}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r6.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r6.1<2>:ud    r4.0<0;1,0>:ud    r10.6<0;1,0>:ud  {I@1}
(W)     send.ugm (1|M0)          r5       r6      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r25.0<0;1,0>:ud   r5.0<0;1,0>:ud   {$4.dst}
(W)     cmp (16|M16)  (lt)f0.0   null<1>:d     r25.0<0;1,0>:ud   r5.0<0;1,0>:ud  
(~f0.0) goto (32|M0)                         L656                  L6344                
L560:
(W)     add (1|M0)               r3.0<1>:d     r25.0<0;1,0>:d    512:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shr (1|M0)               r4.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r10.7<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r6.0<0;0>:ud      r4.0<0;0>:ud      r10.6<0>:ud      {I@1}
(W)     send.ugm (1|M0)          r25      r12     null:0  0x0            0x02108580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x1t.a64
L656:
        join (32|M0)                         L6344                                
L672:
        sync.nop                             null                             {Compacted,$5.dst}
(W)     shl (1|M0)               r3.0<1>:d     r25.0<0;1,0>:d    2:w               {Compacted,$0.dst}
(W)     add (1|M0)               r3.1<1>:d     r25.0<0;1,0>:d    256:w               {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r4.0<1>:ud    r3.0<0;1,0>:ud    r9.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shl (1|M0)               r4.1<1>:d     r3.1<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$1.dst}
(W)     addc (1|M0)              r5.0<1>:ud    r4.1<0;1,0>:ud    r9.4<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r25.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r5.2<1>:ud    r3.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r4.0<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r14.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@4}
(W)     add3 (1|M0)              r12.1<2>:ud   r6.0<0;0>:ud      r5.1<0;0>:ud      r9.5<0>:ud       {I@3}
(W)     add3 (1|M0)              r14.1<2>:ud   r11.0<0;0>:ud     r5.2<0;0>:ud      r9.5<0>:ud       {I@2}
(W)     send.ugm (1|M0)          r24      r12     null:0  0x0            0x02108580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     send.ugm (1|M0)          r26      r14     null:0  0x0            0x02108580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        sync.nop                             null                             {Compacted,$7.dst}
(W)     or (1|M0)                r10.6<1>:d    r24.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted,$6.dst}
(W)     or (1|M0)                r10.7<1>:d    r24.0<0;1,0>:d    r26.0<0;1,0>:d   {Compacted}
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r10.6<0;1,0>:d    0:w               {I@2}
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r10.7<0;1,0>:d    0:w               {I@2}
(f1.0)  goto (32|M0)                         L6344                  L6344                
L944:
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r26.0<0;1,0>:d    0:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r26.0<0;1,0>:d    0:w               {Compacted}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r24.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W&~f0.0) cmp (16|M0) (eq)f0.0   null<1>:d     r24.0<0;1,0>:d    0:w              
(W)     or (1|M16)               f0.1<1>:uw    f0.1<0;1,0>:uw    r3.0<0;1,0>:uw   {I@2}
(W)     mov (1|M0)               r24.1<1>:f    r68.1<0;1,0>:f                   {Compacted}
(f0.0)  goto (32|M0)                         L1552                  L1552                
L1048:
(W)     mul (1|M0)               acc0.0<1>:ud  r7.3<0;1,0>:ud    r24.2<0;1,0>:uw  {F@1}
(W)     mach (1|M0)              r4.0<1>:ud    r7.3<0;1,0>:ud    r24.1<0;1,0>:ud  {AccWrEn}
        mov (16|M0)              r12.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (16|M16)             r14.0<1>:d    r2.0<1;1,0>:uw                  
        addc (8|M0)              r16.0<1>:ud   r3.0<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r5.0<1>:hf    0x1:hf                             
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
        addc (8|M8)              r17.0<1>:ud   r3.0<0;1,0>:ud    r13.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
        addc (8|M16)             r20.0<1>:ud   r3.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,I@5}
        or (16|M0)    (eq)f1.0   null<1>:d     r16.0<1;1,0>:d    r7.0<0;1,0>:d    {I@3}
        add (8|M16)              r22.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
        addc (8|M24)             r21.0<1>:ud   r3.0<0;1,0>:ud    r15.0<1;1,0>:ud  {AccWrEn}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r18.0<1;1,0>:d    0:w               {I@5}
        add (8|M24)              r23.0<1>:ud   acc0.0<1;1,0>:ud  r4.0<0;1,0>:ud  
        or (16|M16)   (eq)f0.0   null<1>:d     r20.0<1;1,0>:d    r7.0<0;1,0>:d    {I@3}
        cmp (16|M16)  (eq)f1.0   null<1>:d     r22.0<1;1,0>:d    0:w               {I@2}
(f0.0)  sel (16|M16)             acc0.0<1>:uw  r5.0<0;1,0>:uw    0x0:uw              {F@1}
(f1.0)  sel (16|M16)             acc2.0<1>:uw  r5.0<0;1,0>:uw    0x0:uw             
        and (16|M16)  (ne)f1.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
(~f1.0) goto (32|M0)                         L1488                  L1488                
L1384:
(W)     add (1|M0)               r3.0<1>:d     r24.0<0;1,0>:d    -1:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r25.0<0;1,0>:d    1:w               {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r9.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r6.0<0;0>:ud      r9.7<0>:ud       {I@1}
(W)     send.ugm (1|M0)          null     r12     r4:1    0x0            0x02008584           {A@1,$8} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L1488:
        join (32|M0)                         L1552                                
L1504:
(W)     cmp (1|M0)    (eq)f1.0   null<1>:d     r10.2<0;1,0>:d    2:w              
(W&~f1.0) sel (1|M0)             r10.7<1>:d    r26.0<0;1,0>:d    0:w              
        goto (32|M0)                         L1552                  L1688                
L1552:
        join (32|M0)                         L1688                                
L1568:
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r24.0<0;1,0>:d    0:w              
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r24.0<0;1,0>:d    0:w               {Compacted}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r10.2<0;1,0>:d    2:w              
(W)     mov (1|M0)               r3.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(W&f0.0) cmp (16|M0)  (eq)f0.0   null<1>:d     r10.2<0;1,0>:d    2:w              
(W)     and (1|M16)              f0.1<1>:uw    f0.1<0;1,0>:uw    r3.0<0;1,0>:uw   {I@2}
(f0.0)  goto (32|M0)                         L1688                  L6344                
L1664:
(W)     cmp (1|M0)    (eq)f0.0   null<1>:d     r10.2<0;1,0>:d    2:w               {Compacted}
(W&~f0.0) sel (1|M0)             r10.7<1>:d    r26.0<0;1,0>:d    0:w              
L1688:
        join (32|M0)                         L6344                                
L1704:
(W)     mul (1|M0)               acc0.0<1>:d   r7.3<0;1,0>:d     r24.2<0;1,0>:uw 
(W)     mach (1|M0)              r4.0<1>:d     r7.3<0;1,0>:d     r24.1<0;1,0>:d   {$8.src}
        add3 (16|M0)             r66.0<1>:d    r4.0<0;0>:d       r1.0<1;0>:uw      r7.0<0>:d        {I@1}
        add3 (16|M16)            r64.0<1>:d    r4.0<0;0>:d       r2.0<1;0>:uw      r7.0<0>:d       
        cmp (16|M0)   (lt)f0.0   null<1>:d     r66.0<1;1,0>:ud   r10.1<0;1,0>:ud  {I@2}
        cmp (16|M16)  (lt)f0.0   null<1>:d     r64.0<1;1,0>:ud   r10.1<0;1,0>:ud  {I@2}
(~f0.0) goto (32|M0)                         L6344                  L6344                
L1816:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r10.7<0;1,0>:d    0:w              
(W)     shl (1|M0)               r69.7<1>:d    r10.0<0;1,0>:d    1:w               {Compacted}
(W)     add (1|M0)               r3.0<1>:d     r24.0<0;1,0>:d    -1:w               {Compacted}
(W)     mov (1|M0)               r69.6<1>:ud   f1.0<0;1,0>:ud                   {Compacted}
(W)     add (1|M0)               r4.0<1>:d     r10.7<0;1,0>:d    -1:w               {Compacted}
(W)     mov (1|M0)               f0.0<1>:ud    r69.6<0;1,0>:ud                  {I@2}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r10.7<0;1,0>:d    0:w              
(W)     add (1|M0)               r4.1<1>:d     r69.7<0;1,0>:d    r10.1<0;1,0>:d  
(W)     mul (2|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r10.0<2;1,0>:uw  {Compacted}
(W)     mov (1|M0)               r69.6<1>:ud   f0.0<0;1,0>:ud                   {Compacted}
(W)     mach (2|M0)              r100.0<1>:d   r3.0<0;1,0>:d     r10.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               f1.0<1>:ud    r69.6<0;1,0>:ud                  {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r4.2<0;1,0>:uw   {Compacted}
(W)     mach (1|M0)              r101.0<1>:d   r4.0<0;1,0>:d     r4.1<0;1,0>:d    {Compacted}
(W)     mul (2|M0)               acc0.0<1>:d   r25.0<0;1,0>:d    r10.0<2;1,0>:uw  {Compacted}
(W&~f1.0) cmp (16|M0) (eq)f1.0   null<1>:d     r24.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r10.6<1>:f    r7.6<0;1,0>:f                   
(W)     mov (1|M0)               r69.5<1>:d    r8.0<0;1,0>:d                   
(W)     mov (1|M0)               r69.6<1>:ud   f1.0<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r69.4<1>:d    r8.1<0;1,0>:d                   
(W)     mov (1|M0)               f0.0<1>:ud    r69.6<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r69.3<1>:d    r8.2<0;1,0>:d                   
(W)     mov (1|M0)               r69.2<1>:d    r8.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.7<1>:d     r8.6<0;1,0>:d                   
(W&~f0.0) cmp (16|M16) (eq)f0.0  null<1>:d     r24.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r2.6<1>:d     r8.7<0;1,0>:d                   
(W)     mov (1|M0)               r2.5<1>:d     r9.0<0;1,0>:d                   
(W)     mov (1|M0)               r69.6<1>:ud   f0.0<0;1,0>:ud                   {Compacted}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r24.0<0;1,0>:d    0:w               {Compacted}
(W)     cmp (16|M16)  (eq)f0.0   null<1>:d     r24.0<0;1,0>:d    0:w              
(W&~f0.0) cmp (16|M0) (ne)f0.0   null<1>:d     r10.2<0;1,0>:d    1:w              
(W&~f0.0) cmp (16|M16) (ne)f0.0  null<1>:d     r10.2<0;1,0>:d    1:w              
(W)     mov (1|M0)               r2.4<1>:d     r9.1<0;1,0>:d                   
(W)     mov (1|M0)               r2.1<1>:d     r8.4<0;1,0>:d                   
(W)     mov (1|M0)               r2.0<1>:d     r8.5<0;1,0>:d                   
(W)     mov (1|M0)               r2.3<1>:d     r9.2<0;1,0>:d                   
(W)     mov (1|M0)               r2.2<1>:d     r9.3<0;1,0>:d                   
(W)     mach (2|M0)              r69.0<1>:d    r25.0<0;1,0>:d    r10.0<1;1,0>:d   {Compacted}
(W)     mov (1|M0)               r10.2<1>:d    r7.7<0;1,0>:d                   
L2328:
        cmp (16|M0)   (lt)f1.0   null<1>:d     r66.0<1;1,0>:ud   r10.0<0;1,0>:ud 
        cmp (16|M16)  (lt)f1.0   null<1>:d     r64.0<1;1,0>:ud   r10.0<0;1,0>:ud 
        add (16|M0)              r98.0<1>:d    r100.1<0;1,0>:d   r66.0<1;1,0>:d   {Compacted}
        add (16|M16)             r96.0<1>:d    r100.1<0;1,0>:d   r64.0<1;1,0>:d   {Compacted}
        add (16|M0)              r94.0<1>:d    r101.0<0;1,0>:d   r66.0<1;1,0>:d   {Compacted}
        add (16|M16)             r90.0<1>:d    r101.0<0;1,0>:d   r64.0<1;1,0>:d   {Compacted}
(~f1.0) goto (32|M0)                         L4744                  L4744                
L2408:
        sync.nop                             null                             {Compacted,$2.src}
        shl (16|M0)              r4.0<1>:d     r94.0<1;1,0>:d    4:w               {Compacted,I@3}
        shr (16|M0)              r12.0<1>:ud   r94.0<1;1,0>:ud   28:w               {$14.src}
        addc (8|M0)              r14.0<1>:ud   r4.0<1;1,0>:ud    r10.6<0;1,0>:ud  {AccWrEn,Compacted,A@1}
        sync.nop                             null                             {Compacted,$11.src}
        shl (16|M16)             r16.0<1>:d    r90.0<1;1,0>:d    4:w               {Compacted,$1.src}
        add3 (8|M0)              r18.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r10.2<0>:ud      {I@3}
        addc (8|M8)              r15.0<1>:ud   r5.0<1;1,0>:ud    r10.6<0;1,0>:ud  {AccWrEn}
        sync.allrd                           ($9,$13)                
        add (16|M0)              r20.0<1>:d    r100.0<0;1,0>:d   r66.0<1;1,0>:d   {Compacted,$0.src}
        shr (16|M16)             r22.0<1>:ud   r90.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r19.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r10.2<0>:ud     
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M16)             r24.0<1>:ud   r16.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn,I@6}
        shl (16|M0)              r26.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        add3 (8|M16)             r28.0<1>:ud   acc0.0<1;0>:ud    r22.0<1;0>:ud     r10.2<0>:ud      {I@4}
        addc (8|M24)             r25.0<1>:ud   r17.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn}
        add (16|M16)             r30.0<1>:d    r100.0<0;1,0>:d   r64.0<1;1,0>:d   {Compacted,$14.src}
        shr (16|M0)              r32.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        add3 (8|M24)             r29.0<1>:ud   acc0.0<1;0>:ud    r23.0<1;0>:ud     r10.2<0>:ud     
        addc (8|M0)              r88.0<1>:ud   r26.0<1;1,0>:ud   r69.5<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        shl (16|M16)             r4.0<1>:d     r30.0<1;1,0>:d    4:w               {Compacted,I@4}
        add3 (8|M0)              r86.0<1>:ud   acc0.0<1;0>:ud    r32.0<1;0>:ud     r69.4<0>:ud      {I@4}
        addc (8|M8)              r89.0<1>:ud   r27.0<1;1,0>:ud   r69.5<0;1,0>:ud  {AccWrEn}
        add (16|M0)              r12.0<1>:d    r94.0<1;1,0>:d    r10.0<0;1,0>:d   {Compacted}
        shr (16|M16)             r34.0<1>:ud   r30.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r87.0<1>:ud   acc0.0<1;0>:ud    r33.0<1;0>:ud     r69.4<0>:ud     
        addc (8|M16)             r92.0<1>:ud   r4.0<1;1,0>:ud    r69.5<0;1,0>:ud  {AccWrEn,I@6}
        shl (16|M0)              r16.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@4}
        add3 (8|M16)             r84.0<1>:ud   acc0.0<1;0>:ud    r34.0<1;0>:ud     r69.4<0>:ud      {I@4}
        addc (8|M24)             r93.0<1>:ud   r5.0<1;1,0>:ud    r69.5<0;1,0>:ud  {AccWrEn}
        add (16|M16)             r20.0<1>:d    r90.0<1;1,0>:d    r10.0<0;1,0>:d   {Compacted}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        add3 (8|M24)             r85.0<1>:ud   acc0.0<1;0>:ud    r35.0<1;0>:ud     r69.4<0>:ud     
        addc (8|M0)              r22.0<1>:ud   r16.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn,Compacted,I@6}
        sync.nop                             null                             {Compacted,$15.src}
        shl (16|M16)             r36.0<1>:d    r20.0<1;1,0>:d    4:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$14.dst}
        add3 (8|M0)              r38.0<1>:ud   acc0.0<1;0>:ud    r12.0<1;0>:ud     r10.2<0>:ud      {I@4}
        addc (8|M8)              r23.0<1>:ud   r17.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn}
        shr (16|M16)             r20.0<1>:ud   r20.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r39.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r10.2<0>:ud     
        addc (8|M16)             r30.0<1>:ud   r36.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn,I@5}
        cmp (16|M16)  (eq)f1.0   r16.0<1>:d    r10.7<0;1,0>:d    0:w              
        add3 (8|M16)             r40.0<1>:ud   acc0.0<1;0>:ud    r20.0<1;0>:ud     r10.2<0>:ud      {I@4}
        addc (8|M24)             r31.0<1>:ud   r37.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f1.0   r12.0<1>:d    r10.7<0;1,0>:d    0:w              
        add3 (8|M24)             r41.0<1>:ud   acc0.0<1;0>:ud    r21.0<1;0>:ud     r10.2<0>:ud      {$12.src}
        addc (8|M0)              r82.0<1>:ud   r26.0<1;1,0>:ud   r69.3<0;1,0>:ud  {AccWrEn,Compacted}
        cmp (16|M16)  (eq)f1.0   r36.0<1>:d    r10.7<0;1,0>:d    0:w              
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r32.0<1;0>:ud     r69.2<0>:ud     
        addc (8|M8)              r83.0<1>:ud   r27.0<1;1,0>:ud   r69.3<0;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f1.0   r42.0<1>:d    r10.7<0;1,0>:d    0:w              
        add3 (8|M8)              r9.0<1>:ud    acc0.0<1;0>:ud    r33.0<1;0>:ud     r69.2<0>:ud     
        addc (8|M16)             r80.0<1>:ud   r4.0<1;1,0>:ud    r69.3<0;1,0>:ud  {AccWrEn}
        cmp (16|M16)  (eq)f1.0   r44.0<1>:d    r10.7<0;1,0>:d    0:w              
        cmp (16|M0)   (eq)f1.0   r20.0<1>:d    r10.7<0;1,0>:d    0:w              
        add3 (8|M16)             r78.0<1>:ud   acc0.0<1;0>:ud    r34.0<1;0>:ud     r69.2<0>:ud     
        cmp (16|M16)  (eq)f1.0   r26.0<1>:d    r10.7<0;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,$13.dst}
        cmp (16|M0)   (eq)f1.0   r46.0<1>:d    r10.7<0;1,0>:d    0:w               {$3.dst}
        addc (8|M24)             r81.0<1>:ud   r5.0<1;1,0>:ud    r69.3<0;1,0>:ud  {AccWrEn}
        bfn.0xD8 (16|M16)        r48.0<1>:ud   r16.0<1;0>:ud     r92.0<1;0>:ud     r24.0<1>:ud      // s0&s1|~s0&s2
        add3 (8|M24)             r79.0<1>:ud   acc0.0<1;0>:ud    r35.0<1;0>:ud     r69.2<0>:ud     
        bfn.0xD8 (16|M16)        r50.0<1>:ud   r36.0<1;0>:ud     r84.0<1;0>:ud     r28.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r32.0<1>:ud   r12.0<1;0>:ud     r88.0<1;0>:ud     r14.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r52.0<1>:ud   r20.0<1;0>:ud     r82.0<1;0>:ud     r22.0<1>:ud      {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r4.0<1>:ud    r42.0<1;0>:ud     r86.0<1;0>:ud     r18.0<1>:ud      // s0&s1|~s0&s2
        sync.nop                             null                             {Compacted,$0.dst}
        bfn.0xD8 (16|M16)        r54.0<1>:ud   r44.0<1;0>:ud     r80.0<1;0>:ud     r30.0<1>:ud      {I@7} // s0&s1|~s0&s2
        bfn.0xD8 (16|M0)         r56.0<1>:ud   r46.0<1;0>:ud     r8.0<1;0>:ud      r38.0<1>:ud      // s0&s1|~s0&s2
        bfn.0xD8 (16|M16)        r58.0<1>:ud   r26.0<1;0>:ud     r78.0<1;0>:ud     r40.0<1>:ud      {I@7} // s0&s1|~s0&s2
        mov (8|M0)               r60.0<2>:d    r32.0<1;1,0>:d                   {I@6}
        mov (8|M8)               r62.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M16)              r11.0<2>:d    r48.0<1;1,0>:d                  
        mov (8|M24)              r13.0<2>:d    r49.0<1;1,0>:d                  
        mov (8|M0)               r15.0<2>:d    r52.0<1;1,0>:d                   {I@7}
        mov (8|M8)               r17.0<2>:d    r53.0<1;1,0>:d                  
        mov (8|M16)              r19.0<2>:d    r54.0<1;1,0>:d                   {I@7}
        mov (8|M24)              r21.0<2>:d    r55.0<1;1,0>:d                  
        mov (8|M0)               r60.1<2>:d    r4.0<1;1,0>:d                   
        mov (8|M8)               r62.1<2>:d    r5.0<1;1,0>:d                   
        mov (8|M16)              r11.1<2>:d    r50.0<1;1,0>:d                  
        mov (8|M24)              r13.1<2>:d    r51.0<1;1,0>:d                  
        mov (8|M0)               r15.1<2>:d    r56.0<1;1,0>:d                  
        mov (8|M8)               r17.1<2>:d    r57.0<1;1,0>:d                  
        mov (8|M16)              r19.1<2>:d    r58.0<1;1,0>:d                  
        mov (8|M24)              r21.1<2>:d    r59.0<1;1,0>:d                  
        send.ugm (16|M0)         r46      r60     null:0  0x0            0x08803580           {A@5,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M16)        r38      r11     null:0  0x0            0x08803580           {$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
        send.ugm (16|M0)         r70      r15     null:0  0x0            0x08803580           {A@3,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$3.src}
        send.ugm (16|M16)        r54      r19     null:0  0x0            0x08803580           {A@1,$0} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               f1.0<1>:ud    r69.6<0;1,0>:ud                 
(f1.0)  goto (32|M0)                         L4096                  L4096                
L3752:
        mov (8|M0)               r3.0<2>:d     r88.0<1;1,0>:d                  
        mov (8|M8)               r5.0<2>:d     r89.0<1;1,0>:d                  
        mov (8|M16)              r11.0<2>:d    r92.0<1;1,0>:d                   {$14.src}
        mov (8|M24)              r13.0<2>:d    r93.0<1;1,0>:d                  
        mov (8|M0)               r15.0<2>:d    r82.0<1;1,0>:d                   {$1.src}
        mov (8|M8)               r17.0<2>:d    r83.0<1;1,0>:d                  
        mov (8|M16)              r19.0<2>:d    r80.0<1;1,0>:d                   {$0.src}
        mov (8|M24)              r21.0<2>:d    r81.0<1;1,0>:d                  
        mov (8|M0)               r3.1<2>:d     r86.0<1;1,0>:d                  
        mov (8|M8)               r5.1<2>:d     r87.0<1;1,0>:d                  
        mov (8|M16)              r11.1<2>:d    r84.0<1;1,0>:d                  
        mov (8|M24)              r13.1<2>:d    r85.0<1;1,0>:d                  
        mov (8|M0)               r15.1<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r17.1<2>:d    r9.0<1;1,0>:d                   
        mov (8|M16)              r19.1<2>:d    r78.0<1;1,0>:d                  
        mov (8|M24)              r21.1<2>:d    r79.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (16|M0)         null     r3      r46:8   0x0            0x08003584           {A@7,$2} // wr:4+8, rd:0; store.ugm.d32x4.a64
        send.ugm (16|M16)        null     r11     r38:8   0x0            0x08003584           {A@5,$14} // wr:4+8, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (16|M0)         null     r15     r70:8   0x0            0x08003584           {A@3,$11} // wr:4+8, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$0.dst}
        send.ugm (16|M16)        null     r19     r54:8   0x0            0x08003584           {A@1,$9} // wr:4+8, rd:0; store.ugm.d32x4.a64
L4096:
        join (32|M0)                         L4744                                
L4112:
(~f0.0) goto (32|M0)                         L4744                  L4744                
L4128:
        add (16|M0)              r4.0<1>:d     r69.0<0;1,0>:d    r66.0<1;1,0>:d   {Compacted,$2.src}
        sync.allrd                           ($1,$11,$14)                
        shl (16|M0)              r14.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (16|M16)             r12.0<1>:d    r69.0<0;1,0>:d    r64.0<1;1,0>:d   {Compacted}
        sync.allrd                           ($0,$9)                
        addc (8|M0)              r22.0<1>:ud   r14.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r16.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r15.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r18.0<1>:ud   r4.0<1;1,0>:ud    28:w              
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r30.0<1>:ud   r16.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r20.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        mov (8|M16)              r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r31.0<1>:ud   r17.0<1;1,0>:ud   r2.7<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r24.1<2>:ud   r6.0<1;0>:ud      r18.0<1;0>:ud     r2.6<0>:ud       {I@6}
        mov (8|M24)              r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r14.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r26.1<2>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r2.6<0>:ud       {I@7}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r15.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        add3 (8|M24)             r35.1<2>:ud   r4.0<1;0>:ud      r21.0<1;0>:ud     r2.6<0>:ud       {I@5}
        mov (8|M8)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r4.0<1>:ud    r16.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        add3 (8|M16)             r33.1<2>:ud   r32.0<1;0>:ud     r20.0<1;0>:ud     r2.6<0>:ud      
        mov (8|M16)              r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r5.0<1>:ud    r17.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r26.0<2>:d    r23.0<1;1,0>:d                  
        mov (8|M24)              r35.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M16)              r33.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M24)              r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (16|M0)         null     r24     r46:8   0x0            0x08003584           {A@4,$10} // wr:4+8, rd:0; store.ugm.d32x4.a64
        send.ugm (16|M16)        null     r33     r38:8   0x0            0x08003584           {A@2,$14} // wr:4+8, rd:0; store.ugm.d32x4.a64
        add3 (8|M0)              r37.1<2>:ud   r6.0<1;0>:ud      r18.0<1;0>:ud     r2.4<0>:ud       {$14.src}
        add3 (8|M8)              r39.1<2>:ud   r28.0<1;0>:ud     r19.0<1;0>:ud     r2.4<0>:ud      
        add3 (8|M16)             r41.1<2>:ud   r32.0<1;0>:ud     r20.0<1;0>:ud     r2.4<0>:ud      
        add3 (8|M24)             r43.1<2>:ud   r30.0<1;0>:ud     r21.0<1;0>:ud     r2.4<0>:ud       {I@4}
        mov (8|M0)               r37.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r39.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M16)              r41.0<2>:d    r4.0<1;1,0>:d                   
        mov (8|M24)              r43.0<2>:d    r5.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$1.dst}
        send.ugm (16|M0)         null     r37     r70:8   0x0            0x08003584           {A@3,$15} // wr:4+8, rd:0; store.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$0.dst}
        send.ugm (16|M16)        null     r41     r54:8   0x0            0x08003584           {A@1,$12} // wr:4+8, rd:0; store.ugm.d32x4.a64
L4744:
        join (32|M0)                         L6344                                
L4760:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r10.7<0;1,0>:d    0:w              
(W)     cmp (16|M16)  (eq)f1.0   null<1>:d     r10.7<0;1,0>:d    0:w              
(f1.0)  goto (32|M0)                         L5528                  L5528                
L4808:
        add (16|M0)              r4.0<1>:d     r94.0<1;1,0>:d    r69.7<0;1,0>:d   {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$14.src}
        shl (16|M0)              r12.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
        add (16|M16)             r14.0<1>:d    r90.0<1;1,0>:d    r69.7<0;1,0>:d   {Compacted,$1.src}
        addc (8|M0)              r16.0<1>:ud   r12.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        sync.allrd                           ($0,$9)                
        shl (16|M16)             r18.0<1>:d    r14.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M8)              r17.0<1>:ud   r13.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M16)             r24.0<1>:ud   r18.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn,I@5}
        shr (16|M16)             r14.0<1>:ud   r14.0<1;1,0>:ud   28:w              
        mov (8|M16)              r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r25.0<1>:ud   r19.0<1;1,0>:ud   r10.6<0;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M0)              r27.1<2>:ud   r20.0<1;0>:ud     r4.0<1;0>:ud      r10.2<0>:ud      {I@6}
        mov (8|M24)              r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r29.1<2>:ud   r22.0<1;0>:ud     r5.0<1;0>:ud      r10.2<0>:ud      {I@7}
        add3 (8|M16)             r31.1<2>:ud   r6.0<1;0>:ud      r14.0<1;0>:ud     r10.2<0>:ud      {I@5}
        mov (8|M0)               r27.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M24)             r33.1<2>:ud   r26.0<1;0>:ud     r15.0<1;0>:ud     r10.2<0>:ud      {I@4}
        mov (8|M8)               r29.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M16)              r31.0<2>:d    r24.0<1;1,0>:d                  
        mov (8|M24)              r33.0<2>:d    r25.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (16|M0)         r46      r27     null:0  0x0            0x08803580           {A@3,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$15.src}
        send.ugm (16|M16)        r38      r31     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
(W)     mov (1|M0)               f1.0<1>:ud    r69.6<0;1,0>:ud                 
(f1.0)  goto (32|M0)                         L5528                  L5888                
L5216:
        shl (16|M0)              r4.0<1>:d     r98.0<1;1,0>:d    4:w               {Compacted}
        addc (8|M0)              r18.0<1>:ud   r4.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shl (16|M16)             r12.0<1>:d    r96.0<1;1,0>:d    4:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r5.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r14.0<1>:ud   r98.0<1;1,0>:ud   28:w              
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r26.0<1>:ud   r12.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r16.0<1>:ud   r96.0<1;1,0>:ud   28:w              
        mov (8|M16)              r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        addc (8|M24)             r27.0<1>:ud   r13.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r20.1<2>:ud   r6.0<1;0>:ud      r14.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M24)              r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$14.src}
        add3 (8|M8)              r22.1<2>:ud   r24.0<1;0>:ud     r15.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M16)             r29.1<2>:ud   r28.0<1;0>:ud     r16.0<1;0>:ud     r2.0<0>:ud       {I@5}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M24)             r31.1<2>:ud   r34.0<1;0>:ud     r17.0<1;0>:ud     r2.0<0>:ud       {I@4}
        mov (8|M8)               r22.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M16)              r29.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M24)              r31.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r20     r46:8   0x0            0x08003584           {A@3,$13} // wr:4+8, rd:0; store.ugm.d32x4.a64
        send.ugm (16|M16)        null     r29     r38:8   0x0            0x08003584           {A@1,$14} // wr:4+8, rd:0; store.ugm.d32x4.a64
        goto (32|M0)                         L5528                  L5888                
L5528:
        join (32|M0)                         L5888                                
L5544:
        shl (16|M0)              r4.0<1>:d     r98.0<1;1,0>:d    4:w               {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$14.src}
        addc (8|M0)              r12.0<1>:ud   r4.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        sync.nop                             null                             {Compacted,$11.src}
        shl (16|M16)             r14.0<1>:d    r96.0<1;1,0>:d    4:w               {Compacted,$1.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r5.0<1;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        sync.allrd                           ($9,$13)                
        shr (16|M0)              r22.0<1>:ud   r98.0<1;1,0>:ud   28:w               {$0.src}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M16)             r18.0<1>:ud   r14.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r24.0<1>:ud   r96.0<1;1,0>:ud   28:w               {$10.src}
        mov (8|M16)              r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r19.0<1>:ud   r15.0<1;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r29.1<2>:ud   r6.0<1;0>:ud      r22.0<1;0>:ud     r2.0<0>:ud       {I@6}
        mov (8|M24)              r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r31.1<2>:ud   r16.0<1;0>:ud     r23.0<1;0>:ud     r2.0<0>:ud       {I@7}
        add3 (8|M16)             r33.1<2>:ud   r20.0<1;0>:ud     r24.0<1;0>:ud     r2.0<0>:ud       {I@5}
        mov (8|M0)               r29.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M24)             r35.1<2>:ud   r28.0<1;0>:ud     r25.0<1;0>:ud     r2.0<0>:ud       {I@4}
        mov (8|M8)               r31.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M16)              r33.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M24)              r35.0<2>:d    r19.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$3.dst}
        send.ugm (16|M0)         r46      r29     null:0  0x0            0x08803580           {A@3,$13} // wr:4+0, rd:8; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$15.src}
        send.ugm (16|M16)        r38      r33     null:0  0x0            0x08803580           {A@1,$14} // wr:4+0, rd:8; load.ugm.d32x4.a64
L5888:
        join (32|M0)                         L6344                                
L5904:
(~f0.0) goto (32|M0)                         L6264                  L6264                
L5920:
        add (16|M0)              r4.0<1>:d     r69.1<0;1,0>:d    r66.0<1;1,0>:d   {Compacted,$2.src}
        sync.allrd                           ($1,$11,$14)                
        shl (16|M0)              r14.0<1>:d    r4.0<1;1,0>:d     4:w               {Compacted,I@1}
        add (16|M16)             r12.0<1>:d    r69.1<0;1,0>:d    r64.0<1;1,0>:d   {Compacted}
        addc (8|M0)              r18.0<1>:ud   r14.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M16)             r16.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        sync.allrd                           ($9,$13)                
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M8)              r19.0<1>:ud   r15.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        mov (8|M8)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M16)             r28.0<1>:ud   r16.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@5}
        shr (16|M16)             r12.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        mov (8|M16)              r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M24)             r29.0<1>:ud   r17.0<1;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r21.1<2>:ud   r20.0<1;0>:ud     r4.0<1;0>:ud      r2.2<0>:ud       {I@6}
        mov (8|M24)              r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M8)              r23.1<2>:ud   r26.0<1;0>:ud     r5.0<1;0>:ud      r2.2<0>:ud       {I@7}
        add3 (8|M16)             r30.1<2>:ud   r6.0<1;0>:ud      r12.0<1;0>:ud     r2.2<0>:ud       {I@5}
        mov (8|M0)               r21.0<2>:d    r18.0<1;1,0>:d                  
        add3 (8|M24)             r32.1<2>:ud   r34.0<1;0>:ud     r13.0<1;0>:ud     r2.2<0>:ud       {I@4}
        mov (8|M8)               r23.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M16)              r30.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M24)              r32.0<2>:d    r29.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r21     r46:8   0x0            0x08003584           {A@3,$13} // wr:4+8, rd:0; store.ugm.d32x4.a64
        send.ugm (16|M16)        null     r30     r38:8   0x0            0x08003584           {A@1,$14} // wr:4+8, rd:0; store.ugm.d32x4.a64
L6264:
        join (32|M0)                         L6344                                
L6280:
        add (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    r10.3<0;1,0>:d   {Compacted}
        add (16|M16)             r64.0<1>:d    r64.0<1;1,0>:d    r10.3<0;1,0>:d   {Compacted}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r66.0<1;1,0>:ud   r10.1<0;1,0>:ud  {I@2}
        cmp (16|M16)  (lt)f1.0   null<1>:d     r64.0<1;1,0>:ud   r10.1<0;1,0>:ud  {I@2}
(f1.0)  goto.b (32|M0)                       L6344                  L2328                
L6344:
        join (32|M0)                         L6360                                
L6360:
(W)     mov (8|M0)               r127.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L6384:
(W)     mov (16|M0)              null<1>:ud    0x60918782:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2B9BB1B2:ud                             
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
