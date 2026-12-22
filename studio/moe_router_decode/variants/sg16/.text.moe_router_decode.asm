// Logical subgroup 16 (SIMD16 on the 8-wide hardware), one row a subgroup, 8 rows a group: 33 groups per token. Not hand-edited: ocloc output of a throwaway .cl.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r3.1<0;1,0>:d     3:w               {Compacted,A@1}
(W)     add (1|M0)               r2.1<1>:d     r3.8<0;1,0>:ub    r2.0<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (gt)f0.1   null<1>:d     r2.1<0;1,0>:ud    0x100:uw              {I@1}
(f0.1)  goto (16|M0)                         L984                  L984                
L168:
(W)     shl (1|M0)               r2.7<1>:d     r2.1<0;1,0>:d     12:w              
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     addc (1|M0)              r7.0<1>:ud    r1.2<0;1,0>:ud    r2.7<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r2.1<0;1,0>:d     256:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (8|M0)               r4.8<1>:w     r4.0<1;1,0>:w     8:w               {I@4}
(W)     mov (1|M0)               r2.5<1>:d     r3.6<0;1,0>:d                   
(W)     add (1|M0)               r7.1<1>:ud    r8.0<0;1,0>:ud    r1.3<0;1,0>:ud   {I@3}
        mov (16|M0)              r9.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r5.0<1>:d     r4.0<1;1,0>:uw                   {I@3}
(W&f1.1) sel (1|M0)              r7.2<1>:d     r1.4<0;1,0>:d     r7.0<0;1,0>:d   
(W)     shl (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     13:w               {I@4}
(W&f1.1) sel (1|M0)              r7.3<1>:d     r1.5<0;1,0>:d     r7.1<0;1,0>:d    {I@4}
L360:
        shl (16|M0)              r11.0<1>:d    r5.0<1;1,0>:d     1:w               {Compacted,I@4}
        addc (8|M0)              r13.0<1>:ud   r7.2<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (16|M0)              r26.0<1>:d    r5.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r14.0<1>:ud   r7.2<0;1,0>:ud    r12.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r17.1<2>:ud   r15.0<1;1,0>:ud   r7.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<2>:d    r13.0<1;1,0>:d                  
        add (8|M8)               r19.1<2>:ud   r16.0<1;1,0>:ud   r7.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r19.0<2>:d    r14.0<1;1,0>:d                  
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        send.ugm (16|M0)         r22      r17     null:0  0x0            0x08200B80           {A@2,$1} // wr:4+0, rd:2; load.ugm.d16u32.a64
        add (16|M0)              r26.0<1>:d    r2.6<0;1,0>:d     r26.0<1;1,0>:d   {Compacted}
        send.ugm (16|M0)         r30      r26     null:0  a0.0        0x24200500           {ExBSO,A@1,$2} // wr:2+0, rd:2; load.ugm.d32.a32.bss[a0.0]
        cmp (16|M0)   (lt)f1.0   null<1>:d     r5.0<1;1,0>:ud    0x7F0:uw             
        mov (16|M0)              r24.0<1>:d    r22.0<2;1,0>:uw                  {$1.dst}
        shl (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    16:w               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mad (16|M0)              r9.0<1>:f     r9.0<1;0>:f       r30.0<1;0>:f      r24.0<1>:f       {Compacted,A@1}
(~f1.0) goto (16|M0)                         L632                  L632                
L608:
        add (16|M0)              r5.0<1>:d     r5.0<1;1,0>:d     16:w               {Compacted}
(W)     jmpi                                 L360                                
L632:
        join (16|M0)                         L984                                
L648:
(W)     mov (16|M0)              r28.0<1>:ud   0x0:ud                             
        mov (16|M0)              r28.0<1>:ud   r9.0<1;1,0>:ud                   {F@1}
(W)     add (8|M0)               r21.0<1>:f    r28.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,I@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r37.0<1>:ud   r21.4<1;1,0>:ud                  {F@1}
(W)     add (4|M0)               r32.0<1>:f    r21.0<1;1,0>:f    r37.0<1;1,0>:f   {I@1}
(W)     add (1|M0)               r7.5<1>:f     r32.0<0;1,0>:f    r32.2<0;1,0>:f   {F@1}
(W)     add (1|M0)               r7.6<1>:f     r32.1<0;1,0>:f    r32.3<0;1,0>:f  
(W)     add (1|M0)               r7.4<1>:f     r7.5<0;1,0>:f     r7.6<0;1,0>:f    {F@1}
(~f0.0) goto (16|M0)                         L984                  L984                
L800:
(f1.1)  goto (16|M0)                         L912                  L912                
L816:
(W)     shl (1|M0)               r7.7<1>:d     r2.5<0;1,0>:d     10:w              
(W)     shl (1|M0)               r8.1<1>:d     r2.1<0;1,0>:d     2:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r34.0<1>:f    r7.4<0;1,0>:f                    {Compacted,F@1}
(W)     add (1|M0)               r33.0<1>:ud   r7.7<0;1,0>:d     r8.1<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r33     r34:1   a0.0        0x22008504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
        goto (16|M0)                         L912                  L984                
L912:
        join (16|M0)                         L984                                
L928:
(W)     mov (1|M0)               a0.0<1>:ud    r2.4<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r35.0<1>:ud   r2.5<0;1,0>:d     6:w              
(W)     mov (1|M0)               r36.0<1>:f    r7.4<0;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          null     r35     r36:1   a0.0        0x22008504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L984:
        join (16|M0)                         L1000                                
L1000:
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1024:
(W)     mov (16|M0)              null<1>:ud    0xC452552D:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA2E9B4DC:ud                             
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
