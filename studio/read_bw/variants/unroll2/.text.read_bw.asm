// read_bw variant unroll2: ocloc compile of a throwaway .cl that issues two float4 loads per iteration (element i, then i + global size), added in the same order as the shipped loop; not hand-edited.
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
(W)     shl (1|M0)               r4.3<1>:d     r2.1<0;1,0>:d     7:w               {A@1}
        mov (16|M0)              r8.0<1>:d     r1.0<1;1,0>:uw                  
        add3 (16|M0)             r6.0<1>:d     r4.3<0;0>:d       r8.0<1;0>:d       r4.0<0>:d        {I@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@1}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r10.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(f1.0)  goto (16|M0)                         L448                  L448                
L384:
        mov (16|M0)              r12.0<1>:ud   0x0:ud                             
        mov (16|M0)              r14.0<1>:ud   0x0:ud                             
        mov (16|M0)              r16.0<1>:f    0.0:f                               {Compacted}
        mov (16|M0)              r18.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L448                  L704                
L448:
        join (16|M0)                         L704                                
L464:
        mov (16|M0)              r18.0<1>:ud   0x0:ud                              {F@1}
        mov (16|M0)              r16.0<1>:ud   0x0:ud                             
        mov (16|M0)              r14.0<1>:f    0.0:f                               {Compacted,I@5}
        mov (16|M0)              r12.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r3.0<1>:d     r5.1<0;1,0>:d     1:w               {Compacted,$1.dst}
L520:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r20.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        shl (16|M0)              r30.0<1>:d    r10.0<1;1,0>:d    4:w               {Compacted}
        send.ugm (16|M0)         r22      r20     null:0  a0.0        0x24803500           {ExBSO,A@2,$3} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        send.ugm (16|M0)         r32      r30     null:0  a0.0        0x24803500           {ExBSO,A@1,$4} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        add (16|M0)              r6.0<1>:d     r6.0<1;1,0>:d     r3.0<0;1,0>:d    {Compacted}
        add (16|M0)              r10.0<1>:d    r6.0<1;1,0>:d     r5.1<0;1,0>:d    {Compacted,I@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r10.0<1;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
        add (16|M0)              acc2.0<1>:f   r14.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        add (16|M0)              r44.0<1>:f    r16.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted}
        add (16|M0)              r46.0<1>:f    r18.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        add (16|M0)              r12.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,$4.dst}
        add (16|M0)              r14.0<1>:f    acc2.0<1;1,0>:f   r34.0<1;1,0>:f   {Compacted}
        add (16|M0)              r16.0<1>:f    r44.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r18.0<1>:f    r46.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@4}
(f1.1)  goto.b (16|M0)                       L704                  L520                
L704:
        join (16|M0)                         L720                                
L720:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r6.0<1;1,0>:ud    r5.0<0;1,0>:ud  
(~f0.1) goto (16|M0)                         L832                  L832                
L752:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        shl (16|M0)              r48.0<1>:d    r6.0<1;1,0>:d     4:w               {Compacted}
        send.ugm (16|M0)         r50      r48     null:0  a0.0        0x24803500           {ExBSO,A@1,$5} // wr:2+0, rd:8; load.ugm.d32x4.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        add (16|M0)              r12.0<1>:f    r12.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r14.0<1>:f    r14.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r16.0<1>:f    r16.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@4}
        add (16|M0)              r18.0<1>:f    r18.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,F@4}
L832:
        join (16|M0)                         L848                                
L848:
        add (16|M0)              acc0.0<1>:f   r12.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r16.0<1;1,0>:f   {Compacted,F@3}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted,F@3}
        cmp (16|M0)   (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   123456.0:f              
(~f0.0) goto (16|M0)                         L968                  L968                
L904:
        add (16|M0)              r60.0<1>:d    r4.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted}
(W)     shl (1|M0)               r3.1<1>:d     r2.1<0;1,0>:d     9:w               {Compacted,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        shl (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    2:w               {Compacted,I@3}
        add (16|M0)              r60.0<1>:d    r60.0<1;1,0>:d    r3.1<0;1,0>:d    {Compacted,I@1}
        send.ugm (16|M0)         null     r60     r12:2   a0.0        0x24000504           {ExBSO,A@1,$6} // wr:2+2, rd:0; store.ugm.d32.a32.bss[a0.0]
L968:
        join (16|M0)                         L984                                
L984:
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L1008:
(W)     mov (16|M0)              null<1>:ud    0x8BD6145:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF505097E:ud                             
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
