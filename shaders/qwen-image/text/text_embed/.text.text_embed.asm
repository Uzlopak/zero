L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r2.1<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.0<1>:ud    r3.1<0;1,0>:d     2:w               {I@3}
(W)     shr (1|M0)               r2.5<1>:ud    r1.6<0;1,0>:ud    5:w              
        mov (8|M0)               r4.8<1>:w     0x76543210:v                              
(W)     send.ugm (1|M0)          r5       r4      null:0  a0.0        0x22108500           {ExBSO,A@1,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        shl (8|M0)               r13.0<1>:w    r4.8<1;1,0>:w     2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r10.1<1>:d    r3.6<0;1,0>:d     7:w              
        shl (8|M0)               r25.0<1>:d    r13.0<1;1,0>:uw   2:w               {I@3}
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r2.4<1>:d     r5.0<0;1,0>:d                    {$1.dst}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r2.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r7.0<1>:ud    r2.4<0;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r8.0<1>:ud    r6.0<0;1,0>:ud    r3.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     mul (1|M0)               r2.7<1>:ud    r8.0<0;1,0>:ud    0x22:uw              {I@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r10.0<1>:d    r1.7<0;1,0>:d     r2.7<0;1,0>:d    {I@2}
(W)     mul (1|M0)               acc0.0<1>:d   r3.1<0;1,0>:d     r1.12<0;1,0>:uw 
        add3 (8|M0)              r14.0<1>:d    r10.0<0;0>:d      r13.0<1;0>:uw     2:w               {I@2}
(W)     mov (1|M0)               r11.0<1>:f    r10.0<0;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r12      r11     null:0  a0.0        0x22100B00           {ExBSO,A@1,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     mach (1|M0)              r24.0<1>:d    r3.1<0;1,0>:d     r1.6<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r4.2<1>:d     r24.0<0;1,0>:d    2:w               {Compacted,I@2}
(W)     add (1|M0)               r2.6<1>:ud    r9.0<0;1,0>:ud    r7.0<0;1,0>:ud   {Compacted}
(W)     add (1|M0)               r4.3<1>:d     r2.0<0;1,0>:d     r4.2<0;1,0>:d    {I@2}
        add3 (8|M0)              r25.0<1>:d    r4.3<0;0>:d       r10.1<0;0>:d      r25.0<1>:d       {I@1}
        mov (8|M0)               r26.0<4>:ub   r15.1<4;1,0>:ub                  {$2.dst}
        mov (8|M0)               r27.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r28.0<4>:ub   r15.3<4;1,0>:ub                 
        mov (8|M0)               r16.0<1>:f    r15.0<4;1,0>:b                  
(W)     mov (1|M0)               r4.1<1>:f     r12.0<0;1,0>:hf                  {$3.dst}
        mov (8|M0)               r17.0<1>:f    r26.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r18.0<1>:f    r27.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r19.0<1>:f    r28.0<4;1,0>:b                   {I@1}
        mul (8|M0)               r20.0<1>:f    r4.1<0;1,0>:f     r16.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r21.0<1>:f    r4.1<0;1,0>:f     r17.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r22.0<1>:f    r4.1<0;1,0>:f     r18.0<1;1,0>:f   {Compacted,F@4}
        mul (8|M0)               r23.0<1>:f    r4.1<0;1,0>:f     r19.0<1;1,0>:f   {Compacted,F@4}
        send.ugm (8|M0)          null     r25     r20:4   a0.0        0x22003504           {ExBSO,A@1,$4} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L728:
(W)     mov (16|M0)              null<1>:ud    0x70015106:ud                             
(W)     mov (16|M0)              null<1>:ud    0xD5AC776E:ud                             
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
