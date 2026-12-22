// vec4: SIMD8, one float4 a lane (16 bytes a send, d32x4), grid width / 512; as ocloc compiled a throwaway .cl; not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r5.3<0;1,0>:d     0:w               {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     shl (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     7:w               {Compacted,I@3}
        mov (8|M0)               r8.0<1>:d     r1.0<1;1,0>:uw                  
        add (8|M0)               r8.0<1>:d     r3.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
(f0.1)  goto (8|M0)                          L872                  L872                
L376:
(W)     mov (2|M0)               r9.0<1>:f     r5.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r7       r9      null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r3.1<1>:d     r7.0<0;1,0>:d     r2.6<0;1,0>:d    {$3.dst}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.3<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r7.2<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r4.4<1>:f     r4.3<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.3<1>:f     r3.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r3.4<1>:f     r4.4<0;0>:f       r7.2<0;0>:f       r4.4<0>:f        {F@2}
(W)     mov (1|M0)               r3.2<1>:ud    r4.3<0;1,0>:f                   
(W)     mov (1|M0)               r3.6<1>:ud    r3.3<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r3.5<1>:f     r3.3<0;1,0>:f     r3.4<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.4<1>:d     r5.3<0;1,0>:d     -r3.2<0;1,0>:d   {I@2}
(W)     add (1|M0)               r7.5<1>:d     r3.1<0;1,0>:d     -r3.6<0;1,0>:d   {I@2}
(W)     mov (1|M0)               r3.7<1>:ud    r3.5<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r9.4<1>:f     r7.4<0;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r9.5<1>:f     r7.5<0;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r6.1<1>:f     r3.7<0;1,0>:ud                   {I@1}
(W)     mad (1|M0)               r4.5<1>:f     r3.3<0;0>:f       r6.1<0;0>:f       -r4.3<0>:f       {F@1}
(W)     mad (1|M0)               r4.6<1>:f     r9.5<0;0>:f       r6.1<0;0>:f       -r9.4<0>:f      
(W)     add (1|M0)               r4.7<1>:f     r4.5<0;1,0>:f     r4.6<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r6.2<1>:f     r3.4<0;1,0>:f     r4.7<0;1,0>:f    {F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r6.3<1>:ud    r6.2<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r6.4<1>:d     r6.3<0;1,0>:d     r3.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r6.4<0;1,0>:d     r5.6<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r10.0<1>:d    r6.4<0;1,0>:d     r5.3<0;1,0>:d   
(W)     add (1|M0)               r6.5<1>:d     r3.1<0;1,0>:d     -r10.0<0;1,0>:d  {I@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:ud    r6.5<0;1,0>:ud    r5.3<0;1,0>:ud   {I@1}
(W&~f0.0) sel (1|M0)             r9.2<1>:d     r5.3<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r6.6<1>:d     r3.1<0;0>:d       -r10.0<0;0>:d     -r9.2<0>:d       {I@1}
        goto (8|M0)                          L872                  L904                
L872:
        join (8|M0)                          L904                                
L888:
(W)     mov (1|M0)               r6.6<1>:d     -1:w                              
L904:
        join (8|M0)                          L920                                
L920:
(W)     shr (1|M0)               r6.7<1>:ud    r5.2<0;1,0>:ud    2:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r6.14<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r11.0<1>:d    r2.6<0;1,0>:d     r6.7<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r6.6<0;1,0>:d     r5.8<0;1,0>:uw  
        add3 (8|M0)              acc2.0<1>:d   r11.0<0;0>:d      r8.0<1;0>:d       r4.0<0>:d        {I@2}
(W)     mach (1|M0)              r17.0<1>:d    r6.6<0;1,0>:d     r5.4<0;1,0>:d   
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   4:w              
(W)     add (1|M0)               r7.1<1>:d     r17.0<0;1,0>:d    r5.5<0;1,0>:d    {I@2}
        send.ugm (8|M0)          r13      r12     null:0  a0.0        0x22403500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
(W)     mul (1|M0)               acc0.0<1>:d   r7.1<0;1,0>:d     r6.14<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r18.0<1>:d    r7.1<0;1,0>:d     r6.7<0;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add3 (8|M0)              acc0.0<1>:d   r18.0<0;0>:d      r8.0<1;0>:d       r4.0<0>:d        {I@2}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        shl (8|M0)               r19.0<1>:d    acc0.0<1;1,0>:d   4:w              
        add (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted,I@1}
        send.ugm (8|M0)          null     r19     r13:4   a0.0        0x22003504           {ExBSO,A@1,$5} // wr:1+4, rd:0; store.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1216:
(W)     mov (16|M0)              null<1>:ud    0xCA5A2656:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6AAFC69C:ud                             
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
