// block8 as ocloc compiled it: 128-byte loads, 256-byte stores, 16 lanes of 8 floats.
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
        mov (16|M0)              r71.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        mov (16|M0)              r73.0<1>:d    0:w                              
        mov (8|M0)               r75.0<2>:d    r71.0<1;1,0>:d                   {I@2}
        mov (8|M0)               r75.1<2>:d    r73.0<1;1,0>:d                   {I@2}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r2.2<0;1,0>:uw  
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r3.0<2>:f     r75.0<0;1,0>:f                   {Compacted,I@3}
(W)     mach (1|M0)              r8.0<1>:ud    r4.3<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.1<2>:f     r75.1<0;1,0>:f                   {Compacted,I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r3.2<1>:d     r3.0<1;1,0>:d                    {A@1}
(W)     mov (8|M0)               r12.0<1>:w    0x76543210:v                              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     addc (1|M0)              r5.0<1>:ud    r7.0<0;1,0>:ud    r3.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r10.0<1>:ud   r5.0<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@3}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     add (1|M0)               r3.6<1>:d     r10.0<0;1,0>:d    -r12.0<0;1,0>:uw {I@1}
(W)     add3 (1|M0)              r3.4<1>:ud    r9.0<0;0>:ud      r8.0<0;0>:ud      r3.3<0>:ud      
(W)     shl (1|M0)               r3.7<1>:d     r3.6<0;1,0>:d     3:w               {I@2}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r4.6<1>:d     r3.7<0;1,0>:d     2:w               {I@2}
        mov (8|M8)               r77.0<2>:d    r72.0<1;1,0>:d                  
(W)     add (1|M0)               r29.0<1>:d    r5.4<0;1,0>:d     r4.6<0;1,0>:d    {I@2}
(W)     add (1|M0)               r49.0<1>:d    r5.5<0;1,0>:d     r4.6<0;1,0>:d   
(W)     add (1|M0)               r30.0<1>:ud   r29.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     add (1|M0)               r31.0<1>:ud   r29.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r32.0<1>:ud   r29.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r13      r29     null:0  a0.0        0x2240E500           {ExBSO,$3} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r17      r30     null:0  a0.0        0x2240E500           {ExBSO,A@3,$4} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r21      r31     null:0  a0.0        0x2240E500           {ExBSO,A@2,$5} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r25      r32     null:0  a0.0        0x2240E500           {ExBSO,A@1,$6} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r50.0<1>:ud   r49.0<0;1,0>:ud   0x80:uw             
(W)     add (1|M0)               r51.0<1>:ud   r49.0<0;1,0>:ud   0x100:uw             
(W)     add (1|M0)               r52.0<1>:ud   r49.0<0;1,0>:ud   0x180:uw             
(W)     send.ugm (1|M0)          r33      r49     null:0  a0.0        0x2240E500           {ExBSO,$7} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r37      r50     null:0  a0.0        0x2240E500           {ExBSO,A@3,$8} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r41      r51     null:0  a0.0        0x2240E500           {ExBSO,A@2,$9} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r45      r52     null:0  a0.0        0x2240E500           {ExBSO,A@1,$10} // wr:1+0, rd:4; load.ugm.d32x32t.a32.bss[a0.0]
(W)     add (1|M0)               r69.0<1>:d    r5.6<0;1,0>:d     r4.6<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r70.0<1>:ud   r69.0<0;1,0>:ud   0x100:uw              {I@2}
(W)     add (8|M0)               r12.8<1>:w    r12.0<1;1,0>:w    8:w              
(W)     add (1|M0)               r3.5<1>:ud    r11.0<0;1,0>:ud   r3.4<0;1,0>:ud  
        mov (8|M8)               r77.1<2>:d    r74.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$7.dst}
        add (16|M0)              r53.0<1>:f    r13.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$3.dst}
        add (16|M0)              r55.0<1>:f    r15.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$8.dst}
        add (16|M0)              r57.0<1>:f    r17.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$4.dst}
        add (16|M0)              r59.0<1>:f    r19.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$9.dst}
        add (16|M0)              r61.0<1>:f    r21.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,$5.dst}
        add (16|M0)              r63.0<1>:f    r23.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        add (16|M0)              r65.0<1>:f    r25.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,$6.dst}
        add (16|M0)              r67.0<1>:f    r27.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
(W)     send.ugm (1|M0)          null     r69     r53:8   a0.0        0x2200E704           {ExBSO,A@5,$11} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r70     r61:8   a0.0        0x2200E704           {ExBSO,A@1,$12} // wr:1+8, rd:0; store.ugm.d64x32t.a32.bss[a0.0]
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L1112:
(W)     mov (16|M0)              null<1>:ud    0xFDCF8C65:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6F572034:ud                             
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
