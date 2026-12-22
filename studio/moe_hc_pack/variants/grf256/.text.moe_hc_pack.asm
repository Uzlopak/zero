// moe_hc_pack as ocloc compiles the shipped moe_hc_pack.cl with -cl-intel-256-GRF-per-thread (stateful addressing): 256 GRF, not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r4       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r221.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r222.0<1>:d   r221.1<0;1,0>:d                  {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r4.1<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r222.3<1>:ud  0xBF317200:ud                             
(W)     mov (1|M0)               r222.4<1>:ud  0xB5BFBE8E:ud                             
(W)     mov (1|M0)               r222.4<2>:b   r221.8<0;1,0>:b                 
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r222.0<0;1,0>:d   6:w               {Compacted,I@5}
(W)     mov (8|M0)               r223.0<1>:w   0x76543210:v                              
(W)     shl (1|M0)               r32.0<1>:d    r222.0<0;1,0>:d   16:w               {Compacted}
(W)     mov (1|M0)               a0.2<1>:ud    r4.2<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r11.0<1>:d    r222.4<0;1,0>:ub                 {I@5}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:d                    {I@5}
        shl (8|M0)               r12.0<1>:w    r223.0<1;1,0>:w   6:w               {I@5}
(W)     add (1|M0)               r36.0<1>:d    r32.0<0;1,0>:d    8192:w               {I@5}
(W)     mul (1|M0)               r222.6<1>:d   r222.0<0;1,0>:d   1040:w               {Compacted}
(W)     shl (1|M0)               r224.1<1>:d   r11.0<0;1,0>:d    9:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r6       r3      null:0  a0.0        0x22108500           {ExBSO,A@5,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        mov (8|M0)               r238.0<1>:d   r12.0<1;1,0>:uw                  {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r7.0<1>:ud    r222.6<0;1,0>:d   1024:w               {I@4}
(W)     add (1|M0)               r97.0<1>:d    r32.0<0;1,0>:d    0x8000:uw             
(W)     add (1|M0)               r137.0<1>:d   r32.0<0;1,0>:d    0xC000:uw             
        add3 (8|M0)              r49.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     r36.0<0>:d       {I@5}
(W)     add (1|M0)               r117.0<1>:d   r32.0<0;1,0>:d    0xA000:uw             
(W)     add (1|M0)               r157.0<1>:d   r32.0<0;1,0>:d    0xE000:uw             
        add3 (8|M0)              r116.0<1>:d   r224.1<0;0>:d     r238.0<1;0>:d     r97.0<0>:d       {I@5}
(W)     send.ugm (1|M0)          r10      r7      null:0  a0.0        0x22108500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        send.ugm (8|M0)          r64      r49     null:0  a0.2        0x22804500           {ExBSO,A@4,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        or (8|M0)                r49.0<1>:d    r49.0<1;1,0>:d    32:w               {Compacted,$4.src}
        add3 (8|M0)              r156.0<1>:d   r224.1<0;0>:d     r238.0<1;0>:d     r137.0<0>:d     
        send.ugm (8|M0)          r128     r116    null:0  a0.2        0x22804500           {ExBSO,A@3,$5} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        or (8|M0)                r116.0<1>:d   r116.0<1;1,0>:d   32:w               {Compacted,$5.src}
        add3 (8|M0)              r136.0<1>:d   r224.1<0;0>:d     r238.0<1;0>:d     r117.0<0>:d     
        send.ugm (8|M0)          r80      r49     null:0  a0.2        0x22804500           {ExBSO,A@4,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r168     r156    null:0  a0.2        0x22804500           {ExBSO,A@3,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        or (8|M0)                r156.0<1>:d   r156.0<1;1,0>:d   32:w               {Compacted,$7.src}
        send.ugm (8|M0)          r140     r116    null:0  a0.2        0x22804500           {ExBSO,A@3,$8} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        add3 (8|M0)              r176.0<1>:d   r224.1<0;0>:d     r238.0<1;0>:d     r157.0<0>:d     
(W)     add (1|M0)               r52.0<1>:d    r32.0<0;1,0>:d    16384:w              
(W)     add (1|M0)               r34.0<1>:ud   r2.0<0;1,0>:d     32:w              
        send.ugm (8|M0)          r180     r156    null:0  a0.2        0x22804500           {ExBSO,A@4,$9} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     add (1|M0)               r73.0<1>:d    r32.0<0;1,0>:d    24576:w              
(W)     shl (1|M0)               r222.2<1>:d   r222.0<0;1,0>:d   13:w               {Compacted}
        add3 (8|M0)              r72.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     r52.0<0>:d       {I@4}
(W)     mov (1|M0)               a0.0<1>:ud    r3.7<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r148     r136    null:0  a0.2        0x22804500           {ExBSO,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        add3 (8|M0)              r96.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     r73.0<0>:d       {I@4}
        add3 (8|M0)              r13.0<1>:d    r222.2<0;0>:d     r224.1<0;0>:d     r238.0<1>:d      {I@4}
        send.ugm (8|M0)          r88      r72     null:0  a0.2        0x22804500           {ExBSO,A@4,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        or (8|M0)                r72.0<1>:d    r72.0<1;1,0>:d    32:w               {Compacted,$11.src}
(W)     shl (1|M0)               r224.0<1>:d   r11.0<0;1,0>:d    7:w               {Compacted}
        send.ugm (8|M0)          r108     r96     null:0  a0.2        0x22804500           {ExBSO,A@4,$12} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        or (8|M0)                r96.0<1>:d    r96.0<1;1,0>:d    32:w               {Compacted,$12.src}
        or (8|M0)                r136.0<1>:d   r136.0<1;1,0>:d   32:w               {Compacted,$10.src}
        send.ugm (8|M0)          r100     r72     null:0  a0.2        0x22804500           {ExBSO,A@4,$13} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r14      r13     null:0  a0.0        0x22804500           {ExBSO,$14} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    32:w               {Compacted,$14.src}
        send.ugm (8|M0)          r120     r96     null:0  a0.2        0x22804500           {ExBSO,A@3,$15} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r160     r136    null:0  a0.2        0x22804500           {ExBSO,A@2,$0} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     add (1|M0)               r158.0<1>:d   r222.2<0;1,0>:d   r224.0<0;1,0>:d  {Compacted}
        send.ugm (8|M0)          r188     r176    null:0  a0.2        0x22804500           {ExBSO,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r22      r13     null:0  a0.0        0x22804500           {ExBSO,A@2,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        or (8|M0)                r176.0<1>:d   r176.0<1;1,0>:d   32:w               {Compacted,$1.src}
(W)     mov (1|M0)               a0.0<1>:ud    r4.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r177.0<1>:d   r158.0<0;1,0>:d   2:w               {Compacted,I@3}
        add3 (8|M0)              r33.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     r32.0<0>:d      
        mov (8|M0)               r236.0<1>:d   r223.0<1;1,0>:uw                
        send.ugm (8|M0)          r200     r176    null:0  a0.2        0x22804500           {ExBSO,A@5,$3} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     shl (1|M0)               r222.5<1>:d   r11.0<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r196.0<1>:d   r177.0<0;1,0>:d   r238.0<1;1,0>:d  {Compacted,I@4}
        send.ugm (8|M0)          r40      r33     null:0  a0.2        0x22804500           {ExBSO,A@4,$4} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
(W)     send.ugm (1|M0)          r48      r34     null:0  a0.0        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        or (8|M0)                r33.0<1>:d    r33.0<1;1,0>:d    32:w               {Compacted,$4.src}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
        or (8|M0)                r208.0<1>:d   r196.0<1;1,0>:d   32:w               {Compacted,I@3}
        send.ugm (8|M0)          r56      r33     null:0  a0.2        0x22804500           {ExBSO,A@3,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.2]
        send.ugm (8|M0)          r212     r196    null:0  a0.0        0x22804500           {ExBSO,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.src}
        send.ugm (8|M0)          r32      r208    null:0  a0.0        0x22804500           {ExBSO,A@1,$8} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mul (1|M0)               r53.0<1>:f    r6.0<0;1,0>:f     -1.442695e+00:f               {$2.dst}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r6.0<0;1,0>:f     105.0:f              
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r6.0<0;1,0>:f     -105.0:f              
(W)     rndz (1|M0)              r76.0<1>:f    r53.0<0;1,0>:f                   {Compacted,F@3}
(W)     mad (1|M0)               r98.0<1>:f    -r6.0<0;0>:f      r222.3<0;0>:f     r76.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r159.0<1>:f   r76.0<0;1,0>:f                   {$9}
(W)     mad (1|M0)               r118.0<1>:f   r98.0<0;0>:f      r222.4<0;0>:f     r76.0<0>:f       {Compacted,F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r76.0<1>:ud   0x4F800000:ud                              {F@1}
(W)     mul (1|M0)               r210.0<1>:f   r10.0<0;1,0>:f    -1.442695e+00:f               {$3.dst}
(W)     mul (1|M0)               r76.1<1>:f    r118.0<0;1,0>:f   1.442695e+00:f              
(W)     rndz (1|M0)              r52.0<1>:f    r210.0<0;1,0>:f                  {Compacted,F@2}
(W)     math.exp (1|M0)          r159.1<1>:f   r76.1<0;1,0>:f                   {@2,$10}
(W)     mad (1|M0)               r54.0<1>:f    -r10.0<0;0>:f     r222.3<0;0>:f     r52.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r220.0<1>:f   r52.0<0;1,0>:f                   {$11}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r197.0<1>:f   r159.0<0;1,0>:f   r159.1<0;1,0>:f  {Compacted,$9.dst}
(W)     mad (1|M0)               r75.0<1>:f    r54.0<0;0>:f      r222.4<0;0>:f     r52.0<0>:f       {Compacted,F@2}
(W)     add (1|M0)               r209.0<1>:f   r197.0<0;1,0>:f   1.0:f               {Compacted,F@2}
(W)     mul (1|M0)               r52.1<1>:f    r75.0<0;1,0>:f    1.442695e+00:f               {F@2}
        sync.nop                             null                             {Compacted,$6.src}
(W&~f1.1) sel (1|M0)             r49.0<1>:f    r209.0<0;1,0>:f   1.0:f               {F@2}
(W)     math.exp (1|M0)          r220.1<1>:f   r52.1<0;1,0>:f                   {@2,$9}
(W&~f1.0) sel (1|M0)             r53.0<1>:f    r49.0<0;1,0>:f    inf:f               {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r52.0<1>:f    r220.0<0;1,0>:f   r220.1<0;1,0>:f  {Compacted,$11.dst}
(W)     and (1|M0)    (eq)f1.0   r55.0<1>:d    r53.0<0;1,0>:d    2139095040:d               {F@2}
(W)     and (1|M0)    (eq)f1.1   r74.0<1>:d    r53.0<0;1,0>:d    2139095040:d              
(W)     and (1|M0)    (eq)f0.1   r72.0<1>:d    r53.0<0;1,0>:d    2139095040:d               {$13.src}
(W)     and (1|M0)               r77.0<1>:d    r53.0<0;1,0>:d    8388607:d              
(W)     and (1|M0)    (eq)f0.0   r73.0<1>:d    r53.0<0;1,0>:d    2139095040:d              
(W&f1.0) sel (1|M0)              r78.0<1>:f    r76.0<0;1,0>:f    1.0:f               {I@6}
(W)     and (1|M0)    (eq)f1.0   r79.0<1>:d    r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r116.0<1>:f   r76.0<0;1,0>:f    1.0:f               {$8.src}
(W)     and (1|M0)    (eq)f1.1   r117.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.1) sel (1|M0)              r96.0<1>:f    r76.0<0;1,0>:f    1.0:f               {$15.src}
(W)     and (1|M0)    (eq)f0.1   r97.0<1>:d    r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.0) sel (1|M0)              r98.0<1>:f    r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f0.0   r99.0<1>:d    r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r118.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.0   r119.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r156.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.1   r157.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.1) sel (1|M0)              r136.0<1>:f   r76.0<0;1,0>:f    1.0:f               {$0.src}
(W)     and (1|M0)    (eq)f0.1   r137.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.0) sel (1|M0)              r138.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f0.0   r139.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r158.1<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.0   r159.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.1) sel (1|M0)              r197.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f1.1   r198.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.1) sel (1|M0)              r176.0<1>:f   r76.0<0;1,0>:f    1.0:f               {$3.src}
(W)     and (1|M0)    (eq)f0.1   r177.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f0.0) sel (1|M0)              r178.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     and (1|M0)    (eq)f0.0   r179.0<1>:d   r53.0<0;1,0>:d    2139095040:d               {F@1}
(W&f1.0) sel (1|M0)              r199.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r55.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&f1.1) sel (1|M0)              r211.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r74.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&f0.1) sel (1|M0)              r209.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r72.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&f0.0) sel (1|M0)              r210.0<1>:f   r76.0<0;1,0>:f    1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r73.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.0) sel (1|M0)             r2.0<1>:f     r78.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r79.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f1.1) sel (1|M0)             r5.0<1>:f     r116.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r117.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f0.1) sel (1|M0)             r3.0<1>:f     r96.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r97.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W&~f0.0) sel (1|M0)             r4.1<1>:f     r98.0<0;1,0>:f    0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r99.0<0;1,0>:ud   0x64000000:ud              {F@1}
(W)     mul (1|M0)               r116.0<1>:f   r53.0<0;1,0>:f    r5.0<0;1,0>:f    {Compacted}
(W&~f1.0) sel (1|M0)             r6.0<1>:f     r118.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r119.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f1.1) sel (1|M0)             r9.0<1>:f     r156.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r157.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f0.1) sel (1|M0)             r7.0<1>:f     r136.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r137.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f0.0) sel (1|M0)             r8.0<1>:f     r138.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r139.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     mul (1|M0)               r98.0<1>:f    r53.0<0;1,0>:f    r3.0<0;1,0>:f    {Compacted}
(W&~f1.0) sel (1|M0)             r10.1<1>:f    r158.1<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r159.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f1.1) sel (1|M0)             r13.0<1>:f    r197.0<0;1,0>:f   0x2F800000:f               {$2.src}
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r198.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f0.1) sel (1|M0)             r11.1<1>:f    r176.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r177.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W&~f0.0) sel (1|M0)             r12.0<1>:f    r178.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r179.0<0;1,0>:ud  0x64000000:ud              {F@1}
(W)     mul (1|M0)               r118.0<1>:f   r53.0<0;1,0>:f    r7.0<0;1,0>:f    {Compacted}
(W&~f1.0) sel (1|M0)             r30.0<1>:f    r199.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r77.0<0;1,0>:d    0:w               {F@1}
(W&~f1.1) sel (1|M0)             r51.0<1>:f    r211.0<0;1,0>:f   0x2F800000:f              
(W)     mul (1|M0)               r138.0<1>:f   r53.0<0;1,0>:f    r11.1<0;1,0>:f   {Compacted}
(W&~f0.1) sel (1|M0)             r49.0<1>:f    r209.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r77.0<0;1,0>:d    0:w               {F@1}
(W&~f0.0) sel (1|M0)             r50.0<1>:f    r210.0<0;1,0>:f   0x2F800000:f              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r77.0<0;1,0>:d    0:w               {F@1}
(W)     math.inv (1|M0)          r2.1<1>:f     r138.0<0;1,0>:f                  {$12}
(W)     mov (1|M0)               r31.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W&~f0.1) cmp (8|M0)  (eq)f0.1   null<1>:d     r72.0<0;1,0>:d    0:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r77.0<0;1,0>:d    0:w              
(W&~f0.0) cmp (8|M0)  (eq)f0.0   null<1>:d     r73.0<0;1,0>:d    0:w              
(W)     math.inv (1|M0)          r209.0<1>:f   r118.0<0;1,0>:f                  {$13}
(W)     mov (1|M0)               f1.1<1>:uw    r31.0<0;1,0>:uw                  {I@4}
(W)     not (1|M0)               r10.4<1>:uw   f0.1<0;1,0>:uw                  
(W&~f1.0) cmp (8|M0)  (eq)f1.0   null<1>:d     r74.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r11.4<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mul (1|M0)               r136.0<1>:f   r53.0<0;1,0>:f    r9.0<0;1,0>:f    {Compacted}
(W)     mul (1|M0)               r158.1<1>:f   r53.0<0;1,0>:f    r49.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r176.0<1>:f   r53.0<0;1,0>:f    r51.0<0;1,0>:f   {Compacted}
(W)     mul (1|M0)               r156.0<1>:f   r53.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r55.0<0;1,0>:d    0:w              
(W)     math.inv (1|M0)          r211.0<1>:f   r136.0<0;1,0>:f                  {@4,$14}
(W)     not (1|M0)               r12.2<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     math.inv (1|M0)          r6.1<1>:f     r158.1<0;1,0>:f                  {@3,$15}
(W)     mov (1|M0)               r31.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r8.1<1>:f     r176.0<0;1,0>:f                  {$0}
(W)     not (1|M0)               r9.2<1>:uw    r31.0<0;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r6.1<0;1,0>:f     r27.0<1;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,F@2}
(W)     math.inv (1|M0)          r4.2<1>:f     r156.0<0;1,0>:f                  {$2}
(W)     mov (1|M0)               r53.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
        mul (8|M0)               acc1.0<1>:f   r8.1<0;1,0>:f     r29.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r118.0<1>:f   acc0.0<1;1,0>:f   r49.0<0;1,0>:f   {Compacted,$13.src}
        mul (8|M0)               r136.0<1>:f   acc1.0<1;1,0>:f   r51.0<0;1,0>:f   {Compacted,$14.src}
(W)     mov (1|M0)               r54.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r55.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r72.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r53.2<0;1,0>:uw                  {I@7}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r79.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r53.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r54.0<0;1,0>:uw                  {I@7}
(W)     not (1|M0)               r13.2<1>:uw   r53.2<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r97.0<0;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,$12.dst}
(W)     mul (1|M0)               r97.0<1>:f    r53.0<0;1,0>:f    r2.0<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r178.0<1>:f   r97.0<0;1,0>:f                   {@1,$1}
(W)     mov (1|M0)               r54.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r30.2<1>:uw   r54.0<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r73.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r74.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r55.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r99.0<0;1,0>:d    0:w              
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               r99.0<1>:f    r53.0<0;1,0>:f    r4.1<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r197.0<1>:f   r99.0<0;1,0>:f                   {@1,$2}
(W)     mov (1|M0)               r55.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r72.0<0;1,0>:uw                 
(W)     not (1|M0)               r31.0<1>:uw   r55.0<0;1,0>:uw                  {I@2}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r117.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r117.0<1>:f   r53.0<0;1,0>:f    r6.0<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r199.0<1>:f   r117.0<0;1,0>:f                  {@1,$3}
(W)     mov (1|M0)               r72.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     not (1|M0)               r49.2<1>:uw   r72.0<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r75.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r76.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r73.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r119.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r119.0<1>:f   r53.0<0;1,0>:f    r8.0<0;1,0>:f    {Compacted,I@1}
(W)     math.inv (1|M0)          r210.0<1>:f   r119.0<0;1,0>:f                  {@1,$4}
(W)     mov (1|M0)               r73.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r74.0<0;1,0>:uw                 
(W)     not (1|M0)               r50.2<1>:uw   r73.0<0;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc2.0<1>:f   r178.0<0;1,0>:f   r14.0<1;1,0>:f   {Compacted,$14.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r137.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r137.0<1>:f   r53.0<0;1,0>:f    r10.1<0;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r73.0<1>:f    acc2.0<1;1,0>:f   r2.0<0;1,0>:f    {Compacted}
(W)     math.inv (1|M0)          r220.0<1>:f   r137.0<0;1,0>:f                  {@2,$5}
(W)     mov (1|M0)               r74.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
(W)     mov (1|M0)               r137.0<1>:ud  0x4F800000:ud                              {$5.src}
        mul (8|M0)               acc3.0<1>:f   r220.0<0;1,0>:f   r22.0<1;1,0>:f   {Compacted,$5.dst}
(W)     not (1|M0)               r51.2<1>:uw   r74.0<0;1,0>:uw                  {I@3}
(W)     mov (1|M0)               r77.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
        mul (8|M0)               r97.0<1>:f    acc3.0<1;1,0>:f   r10.1<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r78.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r75.0<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r139.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r139.0<1>:f   r53.0<0;1,0>:f    r12.0<0;1,0>:f   {Compacted,I@1}
(W)     math.inv (1|M0)          r3.1<1>:f     r139.0<0;1,0>:f                  {@1,$6}
(W)     mov (1|M0)               r75.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r76.0<0;1,0>:uw                 
        mul (8|M0)               acc4.0<1>:f   r3.1<0;1,0>:f     r24.0<1;1,0>:f   {Compacted,$6.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r157.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r157.0<1>:f   r53.0<0;1,0>:f    r30.0<0;1,0>:f   {Compacted,I@1}
        mul (8|M0)               r99.0<1>:f    acc4.0<1;1,0>:f   r12.0<0;1,0>:f   {Compacted,$2.src}
(W)     math.inv (1|M0)          r5.1<1>:f     r157.0<0;1,0>:f                  {@2,$7}
(W)     mov (1|M0)               r76.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
        mul (8|M0)               acc5.0<1>:f   r5.1<0;1,0>:f     r26.0<1;1,0>:f   {Compacted,$7.dst}
(W)     not (1|M0)               r53.2<1>:uw   r76.0<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r79.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r77.0<0;1,0>:d    0:w              
        mul (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   r30.0<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r96.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r77.2<0;1,0>:uw                 
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r159.0<0;1,0>:d   0:w              
(W)     mul (1|M0)               r159.0<1>:f   r53.0<0;1,0>:f    r50.0<0;1,0>:f   {Compacted,I@1}
(W)     math.inv (1|M0)          r7.1<1>:f     r159.0<0;1,0>:f                  {@1,$8}
(W)     mov (1|M0)               r77.2<1>:uw   f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r78.0<0;1,0>:uw                 
        mul (8|M0)               acc6.0<1>:f   r7.1<0;1,0>:f     r28.0<1;1,0>:f   {Compacted,$8.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r177.0<0;1,0>:d   0:w              
(W)     add (1|M0)               r177.0<1>:f   r52.0<0;1,0>:f    1.0:f               {Compacted,I@1}
(W)     not (1|M0)               r52.0<1>:uw   r75.0<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc7.0<1>:f   r197.0<0;1,0>:f   r16.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r119.0<1>:f   acc6.0<1;1,0>:f   r50.0<0;1,0>:f   {Compacted,$4.src}
(W)     and (1|M0)    (eq)f0.0   r55.0<1>:d    r177.0<0;1,0>:d   2139095040:d              
(W)     mov (1|M0)               r78.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r79.0<0;1,0>:uw                 
        mul (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   r4.1<0;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    r78.0<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r72.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r9.2<0;1,0>:uw                  
        mul (8|M0)               acc1.0<1>:f   r209.0<0;1,0>:f   r19.0<1;1,0>:f   {Compacted,$13.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r179.0<0;1,0>:d   0:w              
        sync.nop                             null                             {Compacted,I@1}
(W)     math.inv (1|M0)          r179.0<1>:f   r98.0<0;1,0>:f                   {$2}
        mul (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r14.0<1;1,0>:f    r53.0<0;1,0>:f  
        mul (8|M0)               acc6.0<1>:f   r2.1<0;1,0>:f     r23.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r79.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc4.0<1>:f   r179.0<0;1,0>:f   r15.0<1;1,0>:f   {Compacted,$2.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r96.0<0;1,0>:uw                 
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r27.0<1;1,0>:f    r53.0<0;1,0>:f  
        mul (8|M0)               r98.0<1>:f    acc6.0<1;1,0>:f   r11.1<0;1,0>:f   {Compacted}
(W)     not (1|M0)               r54.0<1>:uw   r79.0<0;1,0>:uw                  {I@2}
(W)     mov (1|M0)               r9.2<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r10.4<0;1,0>:uw                  {F@5}
        mul (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   r3.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r210.0<0;1,0>:f   r20.0<1;1,0>:f   {Compacted,$4.dst}
(W&~f1.1) cmp (8|M0)  (eq)f1.1   null<1>:d     r198.0<0;1,0>:d   0:w              
        sync.nop                             null                             {Compacted,I@1}
(W)     math.inv (1|M0)          r198.0<1>:f   r116.0<0;1,0>:f                  {$2}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r15.0<1;1,0>:f    r53.0<0;1,0>:f  
        mul (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   r8.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc0.0<1>:f   r4.2<0;1,0>:f     r25.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r96.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r198.0<0;1,0>:f   r17.0<1;1,0>:f   {Compacted,$2.dst}
(W)     not (1|M0)               f1.1<1>:uw    r77.2<0;1,0>:uw                 
        mul (8|M0)               acc2.0<1>:f   r199.0<0;1,0>:f   r18.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   r13.0<0;1,0>:f   {Compacted}
(W)     mov (1|M0)               r10.4<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r11.4<0;1,0>:uw                  {F@6}
        mul (8|M0)               acc6.0<1>:f   acc6.0<1;1,0>:f   r5.0<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r6.0<0;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    r96.0<0;1,0>:uw                  {I@4}
        mul (8|M0)               acc0.0<1>:f   r211.0<0;1,0>:f   r21.0<1;1,0>:f   {Compacted,$14.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r26.0<1;1,0>:f    r53.0<0;1,0>:f   {I@4}
(~f1.0) sel (8|M0)               r26.0<1>:f    r118.0<1;1,0>:f   1.0:f              
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r16.0<1;1,0>:f    r53.0<0;1,0>:f   {I@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r9.0<0;1,0>:f    {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     r29.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (8|M0)               r29.0<1>:ud   r48.0<1;1,0>:ud                  {F@1}
(~f1.1) sel (8|M0)               acc5.0<1>:f   acc5.0<1;1,0>:f   1.0:f              
(W)     and (1|M0)    (eq)f1.1   null<1>:d     r177.0<0;1,0>:d   8388607:d               {F@1}
(W)     mov (1|M0)               r11.4<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r72.0<0;1,0>:uw                 
        sync.nop                             null                             {Compacted,$6.dst}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r60.0<1;0>:f      r29.0<0>:f       {Compacted,I@4}
(W&~f1.1) cmp (1|M0)  (eq)f1.1   null<1>:d     r55.0<0;1,0>:d    0:w              
(W&f0.0) sel (1|M0)              r138.0<1>:f   r137.0<0;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r12.2<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r17.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r12.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r9.2<0;1,0>:uw                   {F@1}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r73.0<1;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r13.2<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r18.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
        mad (8|M0)               r18.0<1>:f    acc5.0<1;0>:f     r84.0<1;0>:f      r29.1<0>:f       {Compacted}
(W)     mov (1|M0)               r13.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r10.4<0;1,0>:uw                  {F@2}
(~f0.0) sel (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r30.2<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r19.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r30.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r11.4<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               acc7.0<1>:f   acc7.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r31.0<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r20.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r31.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r12.2<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               r209.0<1>:f   acc6.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r49.2<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r21.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r49.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r13.2<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               r210.0<1>:f   acc2.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r50.2<0;1,0>:uw                  {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r22.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(W)     mov (1|M0)               r50.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r30.2<0;1,0>:uw                  {F@1}
(~f0.0) sel (8|M0)               acc6.0<1>:f   r78.0<1;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r51.2<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r45.0<1;0>:f      r29.0<0>:f       {Compacted,$4.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r23.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r69.0<1;0>:f      r29.1<0>:f       {Compacted,$4.dst}
(W)     mov (1|M0)               r51.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r31.0<0;1,0>:uw                  {F@2}
(~f0.0) sel (8|M0)               acc3.0<1>:f   acc3.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r52.0<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r46.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r93.0<1;0>:f      r29.2<0>:f       {Compacted,$11.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r24.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r113.0<1;0>:f     r29.3<0>:f       {Compacted}
(W)     mov (1|M0)               r52.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r49.2<0;1,0>:uw                  {F@2}
(~f0.0) sel (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r53.2<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r47.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r70.0<1;0>:f      r29.1<0>:f       {Compacted}
(W)     mov (1|M0)               r70.0<1>:ud   0x40000000:ud                              {F@1}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r25.0<1;1,0>:f    r53.0<0;1,0>:f   {I@2}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r94.0<1;0>:f      r29.2<0>:f       {Compacted}
(W)     mov (1|M0)               r53.2<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r50.2<0;1,0>:uw                  {F@2}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r29.0<0>:f       {Compacted}
(W)     or (1|M0)                r40.0<1>:d    r158.0<0;1,0>:d   112:w               {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r64.0<1;0>:f      r29.1<0>:f       {Compacted}
(~f0.0) sel (8|M0)               acc2.0<1>:f   r97.0<1;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r51.2<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r41.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r88.0<1;0>:f      r29.2<0>:f       {Compacted}
(W)     or (1|M0)                r41.0<1>:d    r158.0<0;1,0>:d   120:w               {Compacted,F@2}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r56.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r178.0<1>:f   acc4.0<1;0>:f     r65.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r71.0<1>:f    acc1.0<1;0>:f     r108.0<1;0>:f     r29.3<0>:f       {Compacted}
(~f0.0) sel (8|M0)               acc5.0<1>:f   r98.0<1;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r52.0<0;1,0>:uw                  {F@1}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r42.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r95.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r80.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r57.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r114.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r66.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r18.0<1;0>:f      r104.0<1;0>:f     r29.2<0>:f       {Compacted,$13.dst}
(~f0.0) sel (8|M0)               acc1.0<1>:f   r99.0<1;1,0>:f    1.0:f              
(W)     mov (1|M0)               f0.0<1>:uw    r54.0<0;1,0>:uw                  {F@1}
        mad (8|M0)               r15.0<1>:f    acc5.0<1;0>:f     r81.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    acc0.0<1;0>:f     r115.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r100.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               r100.0<1>:f   acc3.0<1;0>:f     r134.0<1;0>:f     r29.4<0>:f       {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r28.0<1;1,0>:f    r53.0<0;1,0>:f   {I@1}
(~f0.1) sel (8|M0)               acc3.0<1>:f   r136.0<1;1,0>:f   1.0:f              
(W)     not (1|M0)               f0.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted,F@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r82.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r99.0<1>:f    acc6.0<1;0>:f     r133.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r82.0<1>:f    acc2.0<1;0>:f     r120.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r63.0<1;0>:f      r29.0<0>:f       {Compacted}
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r10.0<0;1,0>:f    105.0:f               {I@1}
(W)     mov (1|M0)               r54.0<1>:uw   f0.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f0.0<1>:uw    r53.2<0;1,0>:uw                 
        mad (8|M0)               acc2.0<1>:f   r209.0<1;0>:f     r43.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r87.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    acc1.0<1;0>:f     r102.0<1;0>:f     r29.2<0>:f       {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r54.0<0;1,0>:uw                  {I@2}
        mad (8|M0)               acc6.0<1>:f   r210.0<1;0>:f     r44.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r67.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    acc3.0<1;0>:f     r107.0<1;0>:f     r29.2<0>:f       {Compacted}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   1.0:f              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r55.0<0;1,0>:ud   0x64000000:ud              {F@1}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r68.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r91.0<1;0>:f      r29.2<0>:f       {Compacted}
(~f1.0) sel (8|M0)               acc5.0<1>:f   r119.0<1;1,0>:f   1.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r59.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r26.0<1;0>:f      r61.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r178.0<1;0>:f     r89.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r92.0<1;0>:f      r29.2<0>:f       {Compacted}
(W&~f0.0) sel (1|M0)             r30.0<1>:f    r138.0<0;1,0>:f   0x2F800000:f              
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r62.0<1;0>:f      r29.0<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r90.0<1;0>:f      r29.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r83.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r85.0<1;0>:f      r29.1<0>:f       {Compacted}
(W)     mul (1|M0)               r158.1<1>:f   r177.0<0;1,0>:f   r30.0<0;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r86.0<1;0>:f      r29.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r111.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r109.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r112.0<1;0>:f     r29.3<0>:f       {Compacted}
(W)     math.inv (1|M0)          r22.0<1>:f    r158.1<0;1,0>:f                  {@5,$2}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r110.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r15.0<1;0>:f      r101.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r103.0<1;0>:f     r29.2<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r105.0<1;0>:f     r29.2<0>:f       {Compacted}
(W)     mul (1|M0)               r90.0<1>:f    r22.0<0;1,0>:f    2.0:f               {Compacted,$2.dst}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r106.0<1;0>:f     r29.2<0>:f       {Compacted}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r70.0<0;1,0>:f    r177.0<0;1,0>:f 
        mad (8|M0)               r91.0<1>:f    r71.0<1;0>:f      r128.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r131.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r129.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r132.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r101.0<1>:f   r81.0<1;0>:f      r135.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r130.0<1;0>:f     r29.4<0>:f       {Compacted}
(W)     mul (1|M0)               r110.0<1>:f   r90.0<0;1,0>:f    r30.0<0;1,0>:f   {Compacted,F@7}
        mad (8|M0)               r84.0<1>:f    r63.0<1;0>:f      r122.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r69.0<1;0>:f      r127.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               r86.0<1>:f    r66.0<1;0>:f      r124.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r121.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r123.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r125.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r126.0<1;0>:f     r29.3<0>:f       {Compacted}
        mad (8|M0)               r120.0<1>:f   r100.0<1;0>:f     r154.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r119.0<1>:f   r99.0<1;0>:f      r153.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r111.0<1>:f   r91.0<1;0>:f      r148.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r151.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r149.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r152.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r115.0<1>:f   acc7.0<1;0>:f     r150.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r121.0<1>:f   r101.0<1;0>:f     r155.0<1;0>:f     r29.5<0>:f       {Compacted}
(W&~f0.1) sel (1|M0)             r130.0<1>:f   r110.0<0;1,0>:f   1.0:f              
        mad (8|M0)               r102.0<1>:f   r82.0<1;0>:f      r140.0<1;0>:f     r29.4<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r104.0<1>:f   r84.0<1;0>:f      r142.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r89.0<1;0>:f      r147.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   r86.0<1;0>:f      r144.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r103.0<1>:f   acc3.0<1;0>:f     r141.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   acc0.0<1;0>:f     r143.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   acc4.0<1;0>:f     r145.0<1;0>:f     r29.4<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   acc5.0<1;0>:f     r146.0<1;0>:f     r29.4<0>:f       {Compacted}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r10.0<0;1,0>:f    -105.0:f              
        mad (8|M0)               acc7.0<1>:f   r119.0<1;0>:f     r173.0<1;0>:f     r29.6<0>:f       {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   r111.0<1;0>:f     r168.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r171.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r169.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r172.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r120.0<1;0>:f     r174.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r115.0<1;0>:f     r170.0<1;0>:f     r29.6<0>:f       {Compacted}
(W&~f1.1) sel (1|M0)             r150.0<1>:f   r130.0<0;1,0>:f   2.0:f              
        mad (8|M0)               acc5.0<1>:f   r121.0<1;0>:f     r175.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               r122.0<1>:f   r102.0<1;0>:f     r160.0<1;0>:f     r29.5<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r124.0<1>:f   r104.0<1;0>:f     r162.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   r109.0<1;0>:f     r167.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r106.0<1;0>:f     r164.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r123.0<1>:f   r103.0<1;0>:f     r161.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r125.0<1>:f   r105.0<1;0>:f     r163.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r107.0<1;0>:f     r165.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r128.0<1>:f   r108.0<1;0>:f     r166.0<1;0>:f     r29.5<0>:f       {Compacted}
        mad (8|M0)               r246.0<1>:f   acc7.0<1;0>:f     r193.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r226.0<1>:f   acc3.0<1;0>:f     r188.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r228.0<1>:f   acc2.0<1;0>:f     r191.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r227.0<1>:f   acc1.0<1;0>:f     r189.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r230.0<1>:f   acc6.0<1;0>:f     r192.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r232.0<1>:f   acc0.0<1;0>:f     r194.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r225.0<1>:f   acc4.0<1;0>:f     r190.0<1;0>:f     r29.7<0>:f       {Compacted}
(W&~f0.1) sel (1|M0)             r152.0<1>:f   r150.0<0;1,0>:f   0.0:f              
        mad (8|M0)               r233.0<1>:f   acc5.0<1;0>:f     r195.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r142.0<1>:f   r122.0<1;0>:f     r180.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               r144.0<1>:f   r124.0<1;0>:f     r182.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r129.0<1;0>:f     r187.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r126.0<1;0>:f     r184.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r123.0<1;0>:f     r181.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r125.0<1;0>:f     r183.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r127.0<1;0>:f     r185.0<1;0>:f     r29.6<0>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r128.0<1;0>:f     r186.0<1;0>:f     r29.6<0>:f       {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (8|M0)               r153.0<1>:f   r212.0<1;0>:f     r226.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r156.0<1>:f   r213.0<1;0>:f     r227.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r157.0<1>:f   r214.0<1;0>:f     r225.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r159.0<1>:f   r215.0<1;0>:f     r228.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r160.0<1>:f   r216.0<1;0>:f     r230.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r161.0<1>:f   r217.0<1;0>:f     r246.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r164.0<1>:f   r218.0<1;0>:f     r232.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r165.0<1>:f   r219.0<1;0>:f     r233.0<1;0>:f     r152.0<0>:f      {Compacted}
        mad (8|M0)               r231.0<1>:f   r142.0<1;0>:f     r200.0<1;0>:f     r29.7<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r229.0<1>:f   r144.0<1;0>:f     r202.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r245.0<1>:f   acc2.0<1;0>:f     r207.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r247.0<1>:f   acc3.0<1;0>:f     r204.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r234.0<1>:f   acc4.0<1;0>:f     r201.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r235.0<1>:f   acc5.0<1;0>:f     r203.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r250.0<1>:f   acc6.0<1;0>:f     r205.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r244.0<1>:f   acc7.0<1;0>:f     r206.0<1;0>:f     r29.7<0>:f       {Compacted}
        mov (8|M0)               r182.0<1>:ud  r153.0<1;1,0>:ud                
        mov (8|M0)               r183.0<1>:ud  r156.0<1;1,0>:ud                
        mov (8|M0)               r184.0<1>:ud  r157.0<1;1,0>:ud                
        mov (8|M0)               r185.0<1>:ud  r159.0<1;1,0>:ud                
        mov (8|M0)               r186.0<1>:ud  r160.0<1;1,0>:ud                
        mov (8|M0)               r187.0<1>:ud  r161.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r188.0<1>:ud  r164.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r189.0<1>:ud  r165.0<1;1,0>:ud                 {F@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               r168.0<1>:f   r32.0<1;0>:f      r231.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r172.0<1>:f   r34.0<1;0>:f      r229.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r181.0<1>:f   r39.0<1;0>:f      r245.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r176.0<1>:f   r36.0<1;0>:f      r247.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r169.0<1>:f   r33.0<1;0>:f      r234.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r173.0<1>:f   r35.0<1;0>:f      r235.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r177.0<1>:f   r37.0<1;0>:f      r250.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        mad (8|M0)               r180.0<1>:f   r38.0<1;0>:f      r244.0<1;0>:f     r152.0<0>:f      {Compacted,F@7}
        send.ugm (8|M0)          null     r196    r182:8  a0.0        0x22004504           {ExBSO,A@1,$4} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mov (8|M0)               r190.0<1>:ud  r168.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r192.0<1>:ud  r172.0<1;1,0>:ud                 {F@7}
        mov (8|M0)               r197.0<1>:ud  r181.0<1;1,0>:ud                 {F@6}
        mov (8|M0)               r194.0<1>:ud  r176.0<1;1,0>:ud                 {F@5}
        mov (8|M0)               r191.0<1>:f   r169.0<1;1,0>:f                  {Compacted,F@4}
        mov (8|M0)               r193.0<1>:f   r173.0<1;1,0>:f                  {Compacted,F@4}
        mov (8|M0)               r195.0<1>:f   r177.0<1;1,0>:f                  {Compacted,F@4}
        sync.nop                             null                             {Compacted,$4.src}
        mov (8|M0)               r196.0<1>:f   r180.0<1;1,0>:f                  {Compacted,F@4}
        add (8|M0)               r198.0<1>:d   r224.1<0;1,0>:d   r238.0<1;1,0>:d  {Compacted}
        mul (8|M0)               acc4.0<1>:f   r159.0<1;1,0>:f   r159.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc5.0<1>:f   r165.0<1;1,0>:f   r165.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc6.0<1>:f   r173.0<1;1,0>:f   r173.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r208    r190:8  a0.0        0x22004504           {ExBSO,A@2,$5} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
        or (8|M0)                r199.0<1>:d   r198.0<1;1,0>:d   32:w               {Compacted,I@2}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r157.0<1;0>:f     r157.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r164.0<1;0>:f     r164.0<1>:f     
        mul (8|M0)               acc7.0<1>:f   r181.0<1;1,0>:f   r181.0<1;1,0>:f  {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r172.0<1;0>:f     r172.0<1>:f     
(W)     or (1|M0)                r30.0<1>:d    r158.0<0;1,0>:d   8:w               {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r156.0<1;0>:f     r156.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r161.0<1;0>:f     r161.0<1>:f     
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r180.0<1;0>:f     r180.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r169.0<1;0>:f     r169.0<1>:f     
(W)     or (1|M0)                r31.0<1>:d    r158.0<0;1,0>:d   16:w               {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r153.0<1;0>:f     r153.0<1>:f     
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r160.0<1;0>:f     r160.0<1>:f     
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r177.0<1;0>:f     r177.0<1>:f     
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r168.0<1;0>:f     r168.0<1>:f     
(W)     or (1|M0)                r32.0<1>:d    r158.0<0;1,0>:d   24:w               {Compacted}
        or (8|M0)                r29.0<1>:d    r158.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     or (1|M0)                r33.0<1>:d    r158.0<0;1,0>:d   40:w               {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc7.0<1;0>:f     r176.0<1;0>:f     r176.0<1>:f     
(W)     or (1|M0)                r34.0<1>:d    r158.0<0;1,0>:d   48:w               {Compacted}
        add (8|M0)               r44.0<1>:d    r30.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@6}
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
(W)     or (1|M0)                r35.0<1>:d    r158.0<0;1,0>:d   56:w               {Compacted}
        add (8|M0)               r45.0<1>:d    r31.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        add (8|M0)               r46.0<1>:d    r32.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
(W)     mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
(W)     or (1|M0)                r36.0<1>:d    r158.0<0;1,0>:d   72:w               {Compacted}
        shl (8|M0)               r43.0<1>:d    r29.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     or (1|M0)                r37.0<1>:d    r158.0<0;1,0>:d   80:w               {Compacted}
        add (8|M0)               r47.0<1>:d    r33.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        add (8|M0)               r28.0<1>:f    acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     or (1|M0)                r38.0<1>:d    r158.0<0;1,0>:d   88:w               {Compacted}
        add (8|M0)               r48.0<1>:d    r34.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        shl (8|M0)               r44.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@7}
        add (8|M0)               r49.0<1>:d    r35.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        shl (8|M0)               r45.0<1>:d    r45.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     or (1|M0)                r39.0<1>:d    r158.0<0;1,0>:d   104:w               {Compacted}
        shl (8|M0)               r46.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted,I@7}
        add (8|M0)               r50.0<1>:d    r36.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        or (8|M0)                r62.0<1>:d    r43.0<1;1,0>:d    128:w               {Compacted,I@7}
        add (8|M0)               r51.0<1>:d    r37.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        shl (8|M0)               r47.0<1>:d    r47.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     mov (4|M0)               r42.0<1>:ud   r28.4<1;1,0>:ud                  {F@1}
        add (8|M0)               r52.0<1>:d    r38.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted}
        shl (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r49.0<1>:d    r49.0<1;1,0>:d    2:w               {Compacted,I@7}
        or (8|M0)                r67.0<1>:d    r43.0<1;1,0>:d    256:w               {Compacted}
        add (8|M0)               r53.0<1>:d    r39.0<0;1,0>:d    r236.0<1;1,0>:d  {Compacted,I@7}
        add (8|M0)               acc6.0<1>:d   r40.0<0;1,0>:d    r236.0<1;1,0>:d 
        shl (8|M0)               r50.0<1>:d    r50.0<1;1,0>:d    2:w               {Compacted,I@7}
        add (8|M0)               acc4.0<1>:d   r41.0<0;1,0>:d    r236.0<1;1,0>:d 
        shl (8|M0)               r51.0<1>:d    r51.0<1;1,0>:d    2:w               {Compacted,I@7}
(W)     add (4|M0)               r56.0<1>:f    r28.0<1;1,0>:f    r42.0<1;1,0>:f   {I@7}
        shl (8|M0)               r52.0<1>:d    r52.0<1;1,0>:d    2:w               {Compacted,I@7}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r223.0<1;1,0>:w   0:w              
        or (8|M0)                r72.0<1>:d    r43.0<1;1,0>:d    384:w               {Compacted}
        shl (8|M0)               r53.0<1>:d    r53.0<1;1,0>:d    2:w               {Compacted,I@7}
        shl (8|M0)               r54.0<1>:d    acc6.0<1;1,0>:d   2:w              
        shl (8|M0)               r55.0<1>:d    acc4.0<1;1,0>:d   2:w              
(W)     add (1|M0)               r76.0<1>:f    r56.0<0;1,0>:f    r56.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r76.1<1>:f    r56.1<0;1,0>:f    r56.3<0;1,0>:f  
        cmp (8|M0)    (eq)f1.1   null<1>:w     r223.0<1;1,0>:w   0:w              
(W)     add (1|M0)               r237.0<1>:f   r76.0<0;1,0>:f    r76.1<0;1,0>:f   {Compacted,F@1}
        send.ugm (8|M0)          r200     r198    null:0  a0.0        0x22804500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r208     r199    null:0  a0.0        0x22804500           {ExBSO,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r57.0<1>:f    r153.0<1;1,0>:f   r200.0<1;1,0>:f  {Compacted,$6.dst}
        mul (8|M0)               r58.0<1>:f    r156.0<1;1,0>:f   r201.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r59.0<1>:f    r157.0<1;1,0>:f   r202.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r60.0<1>:f    r159.0<1;1,0>:f   r203.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r61.0<1>:f    r160.0<1;1,0>:f   r204.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r43     r57:1   a0.0        0x22000504           {ExBSO,A@5,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r63.0<1>:f    r161.0<1;1,0>:f   r205.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r44     r58:1   a0.0        0x22000504           {ExBSO,A@5,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r64.0<1>:f    r164.0<1;1,0>:f   r206.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r45     r59:1   a0.0        0x22000504           {ExBSO,A@5,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r65.0<1>:f    r165.0<1;1,0>:f   r207.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r46     r60:1   a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r66.0<1>:f    r168.0<1;1,0>:f   r208.0<1;1,0>:f  {Compacted,$7.dst}
        send.ugm (8|M0)          null     r62     r61:1   a0.0        0x22000504           {ExBSO,A@5,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r68.0<1>:f    r169.0<1;1,0>:f   r209.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r47     r63:1   a0.0        0x22000504           {ExBSO,A@5,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r69.0<1>:f    r172.0<1;1,0>:f   r210.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r48     r64:1   a0.0        0x22000504           {ExBSO,A@5,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r70.0<1>:f    r173.0<1;1,0>:f   r211.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r49     r65:1   a0.0        0x22000504           {ExBSO,A@5,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r71.0<1>:f    r176.0<1;1,0>:f   r212.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r67     r66:1   a0.0        0x22000504           {ExBSO,A@5,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r73.0<1>:f    r177.0<1;1,0>:f   r213.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r50     r68:1   a0.0        0x22000504           {ExBSO,A@5,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r74.0<1>:f    r180.0<1;1,0>:f   r214.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r51     r69:1   a0.0        0x22000504           {ExBSO,A@5,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r75.0<1>:f    r181.0<1;1,0>:f   r215.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r52     r70:1   a0.0        0x22000504           {ExBSO,A@5,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r72     r71:1   a0.0        0x22000504           {ExBSO,A@4,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r53     r73:1   a0.0        0x22000504           {ExBSO,A@3,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r54     r74:1   a0.0        0x22000504           {ExBSO,A@2,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r55     r75:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L8544                  L8544                
L8512:
(W)     mov (1|M0)               r2.0<1>:ud    r222.5<0;1,0>:ud                
(W)     send.slm (1|M0)          null     r2      r237:1  0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L8544:
        join (8|M0)                          L8560                                
L8560:
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r222.6<0;1,0>:d   1028:w               {$8.src}
(W)     add3 (1|M0)              r4.1<1>:d     r222.2<0;0>:d     r224.0<0;0>:d     2048:w              
(W)     mov (1|M0)               r36.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r41.0<1>:ud   0x40000000:ud                             
        add3 (8|M0)              r94.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     8192:w              
        add3 (8|M0)              r95.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     8224:w              
(W)     shl (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     2:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r150.0<1>:d   r4.1<0;1,0>:d     8:w               {Compacted}
(W)     or (1|M0)                r151.0<1>:d   r4.1<0;1,0>:d     16:w               {Compacted}
        add (8|M0)               r6.0<1>:d     r5.0<0;1,0>:d     r238.0<1;1,0>:d  {Compacted,I@4}
(W)     or (1|M0)                r152.0<1>:d   r4.1<0;1,0>:d     24:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r4.1<0;1,0>:d     r236.0<1;1,0>:d 
(W)     or (1|M0)                r153.0<1>:d   r4.1<0;1,0>:d     40:w               {Compacted}
(W)     or (1|M0)                r154.0<1>:d   r4.1<0;1,0>:d     48:w               {Compacted}
        or (8|M0)                r7.0<1>:d     r6.0<1;1,0>:d     32:w               {Compacted,I@5}
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22804500           {ExBSO,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:d   r150.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r155.0<1>:d   r4.1<0;1,0>:d     56:w               {Compacted}
        add (8|M0)               acc4.0<1>:d   r151.0<0;1,0>:d   r236.0<1;1,0>:d 
        send.ugm (8|M0)          r20      r7      null:0  a0.0        0x22804500           {ExBSO,A@4,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc6.0<1>:d   r152.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     mov (8|M0)               r148.0<1>:ud  0x0:ud                             
(W)     or (1|M0)                r156.0<1>:d   r4.1<0;1,0>:d     72:w               {Compacted}
        shl (8|M0)               r163.0<1>:d   acc0.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r157.0<1>:d   r4.1<0;1,0>:d     80:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r153.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r158.0<1>:d   r4.1<0;1,0>:d     88:w               {Compacted}
        add (8|M0)               r168.0<1>:d   r154.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted}
        shl (8|M0)               r164.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc2.0<1>:d   r155.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r165.0<1>:d   acc4.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r159.0<1>:d   r4.1<0;1,0>:d     104:w               {Compacted}
        shl (8|M0)               r166.0<1>:d   acc6.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r160.0<1>:d   r4.1<0;1,0>:d     112:w               {Compacted}
        add (8|M0)               r170.0<1>:d   r156.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted}
        or (8|M0)                r182.0<1>:d   r163.0<1;1,0>:d   128:w               {Compacted}
(W)     or (1|M0)                r161.0<1>:d   r4.1<0;1,0>:d     120:w               {Compacted}
        add (8|M0)               r171.0<1>:d   r157.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted}
        shl (8|M0)               r167.0<1>:d   acc0.0<1;1,0>:d   2:w              
        add (8|M0)               acc0.0<1>:d   r158.0<0;1,0>:d   r236.0<1;1,0>:d 
        shl (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r169.0<1>:d   acc2.0<1;1,0>:d   2:w              
        or (8|M0)                r187.0<1>:d   r163.0<1;1,0>:d   256:w               {Compacted}
        add (8|M0)               acc2.0<1>:d   r159.0<0;1,0>:d   r236.0<1;1,0>:d 
        add (8|M0)               acc4.0<1>:d   r160.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   2:w               {Compacted,I@7}
        add (8|M0)               acc6.0<1>:d   r161.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   2:w               {Compacted,I@7}
        shl (8|M0)               r172.0<1>:d   acc0.0<1;1,0>:d   2:w              
        or (8|M0)                r192.0<1>:d   r163.0<1;1,0>:d   384:w               {Compacted,$5.src}
        shl (8|M0)               r173.0<1>:d   acc2.0<1;1,0>:d   2:w              
        shl (8|M0)               r174.0<1>:d   acc4.0<1;1,0>:d   2:w              
        shl (8|M0)               r175.0<1>:d   acc6.0<1;1,0>:d   2:w              
(W)     mul (1|M0)               r8.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
(W)     rndz (1|M0)              r28.0<1>:f    r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mad (1|M0)               r30.0<1>:f    -r3.0<0;0>:f      r222.3<0;0>:f     r28.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r32.0<1>:f    r28.0<0;1,0>:f                   {$12}
(W)     mad (1|M0)               r31.0<1>:f    r30.0<0;0>:f      r222.4<0;0>:f     r28.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               r28.1<1>:f    r31.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r32.1<1>:f    r28.1<0;1,0>:f                   {@1,$13}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mul (1|M0)               r33.0<1>:f    r32.0<0;1,0>:f    r32.1<0;1,0>:f   {Compacted,$12.dst}
(W)     add (1|M0)               r34.0<1>:f    r33.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f1.0   r35.0<1>:d    r34.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r34.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f0.0   null<1>:ud    r35.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f1.0) sel (1|M0)              r37.0<1>:f    r36.0<0;1,0>:f    1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r35.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r3.0<0;1,0>:f     105.0:f              
(W&~f0.0) sel (1|M0)             r38.0<1>:f    r37.0<0;1,0>:f    0x2F800000:f               {F@2}
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted,F@1}
(W)     cmp (1|M0)    (lt)f0.1   null<1>:f     r3.0<0;1,0>:f     -105.0:f               {A@1}
(W)     mul (1|M0)               r39.0<1>:f    r34.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted}
(W)     math.inv (1|M0)          r40.0<1>:f    r39.0<0;1,0>:f                   {@1,$14}
(W&f0.0) cmp (1|M0)   (eq)f0.0   null<1>:f     r41.0<0;1,0>:f    r34.0<0;1,0>:f  
(W)     mul (1|M0)               r42.0<1>:f    r40.0<0;1,0>:f    2.0:f               {Compacted,$14.dst}
(W)     mul (1|M0)               r43.0<1>:f    r42.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted,F@1}
(W&~f0.0) sel (1|M0)             r44.0<1>:f    r43.0<0;1,0>:f    1.0:f               {F@1}
        sync.nop                             null                             {Compacted,$10.src}
(W&~f1.0) sel (1|M0)             r45.0<1>:f    r44.0<0;1,0>:f    2.0:f               {F@1}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r223.0<1;1,0>:w   0:w               {F@1}
(W&~f0.1) sel (1|M0)             r48.0<1>:f    r45.0<0;1,0>:f    0.0:f               {$14.src}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.nop                             null                             {Compacted,$15.src}
        mad (8|M0)               r49.0<1>:f    r12.0<1;0>:f      r226.0<1;0>:f     r48.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r52.0<1>:f    r13.0<1;0>:f      r227.0<1;0>:f     r48.0<0>:f       {Compacted,$3.src}
        mad (8|M0)               r53.0<1>:f    r14.0<1;0>:f      r225.0<1;0>:f     r48.0<0>:f       {Compacted,$6.src}
        mad (8|M0)               r54.0<1>:f    r15.0<1;0>:f      r228.0<1;0>:f     r48.0<0>:f       {Compacted,$7.src}
        mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r230.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r17.0<1;0>:f      r246.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r18.0<1;0>:f      r232.0<1;0>:f     r48.0<0>:f       {Compacted,$11.src}
        mad (8|M0)               r61.0<1>:f    r19.0<1;0>:f      r233.0<1;0>:f     r48.0<0>:f       {Compacted,$12.src}
        mad (8|M0)               r64.0<1>:f    r20.0<1;0>:f      r231.0<1;0>:f     r48.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r65.0<1>:f    r21.0<1;0>:f      r234.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r22.0<1;0>:f      r229.0<1;0>:f     r48.0<0>:f       {Compacted,$1.src}
        mad (8|M0)               r69.0<1>:f    r23.0<1;0>:f      r235.0<1;0>:f     r48.0<0>:f       {Compacted,$2.src}
        mad (8|M0)               r72.0<1>:f    r24.0<1;0>:f      r247.0<1;0>:f     r48.0<0>:f       {Compacted,$4.src}
        mad (8|M0)               r73.0<1>:f    r25.0<1;0>:f      r250.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r26.0<1;0>:f      r244.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r27.0<1;0>:f      r245.0<1;0>:f     r48.0<0>:f       {Compacted}
        mov (8|M0)               r78.0<1>:ud   r49.0<1;1,0>:ud                 
        mov (8|M0)               r79.0<1>:ud   r52.0<1;1,0>:ud                 
        mov (8|M0)               r80.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r84.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r85.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r87.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r88.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r89.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r6      r78:8   a0.0        0x22004504           {ExBSO,A@1,$8} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               acc4.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r7      r86:8   a0.0        0x22004504           {ExBSO,A@4,$9} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r53.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc7.0<1>:f   r77.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r57.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r49.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r73.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mad (8|M0)               acc5.0<1>:f   acc7.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               r148.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     mov (4|M0)               r162.0<1>:ud  r148.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r176.0<1>:f   r148.0<1;1,0>:f   r162.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r196.0<1>:f   r176.0<0;1,0>:f   r176.2<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r196.1<1>:f   r176.1<0;1,0>:f   r176.3<0;1,0>:f 
(W)     add (1|M0)               r239.0<1>:f   r196.0<0;1,0>:f   r196.1<0;1,0>:f  {Compacted,F@1}
        send.ugm (8|M0)          r96      r94     null:0  a0.0        0x22804500           {ExBSO,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r104     r95     null:0  a0.0        0x22804500           {ExBSO,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r177.0<1>:f   r49.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r178.0<1>:f   r52.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r179.0<1>:f   r53.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r180.0<1>:f   r54.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r181.0<1>:f   r56.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r163    r177:1  a0.0        0x22000504           {ExBSO,A@5,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r183.0<1>:f   r57.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r164    r178:1  a0.0        0x22000504           {ExBSO,A@5,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r184.0<1>:f   r60.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r165    r179:1  a0.0        0x22000504           {ExBSO,A@5,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r185.0<1>:f   r61.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r166    r180:1  a0.0        0x22000504           {ExBSO,A@5,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r186.0<1>:f   r64.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$11.dst}
        send.ugm (8|M0)          null     r182    r181:1  a0.0        0x22000504           {ExBSO,A@5,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r188.0<1>:f   r65.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r167    r183:1  a0.0        0x22000504           {ExBSO,A@5,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r189.0<1>:f   r68.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r168    r184:1  a0.0        0x22000504           {ExBSO,A@5,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r190.0<1>:f   r69.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r169    r185:1  a0.0        0x22000504           {ExBSO,A@5,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r191.0<1>:f   r72.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r187    r186:1  a0.0        0x22000504           {ExBSO,A@5,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r193.0<1>:f   r73.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r170    r188:1  a0.0        0x22000504           {ExBSO,A@5,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r194.0<1>:f   r76.0<1;1,0>:f    r110.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r171    r189:1  a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r195.0<1>:f   r77.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r172    r190:1  a0.0        0x22000504           {ExBSO,A@5,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r192    r191:1  a0.0        0x22000504           {ExBSO,A@4,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r173    r193:1  a0.0        0x22000504           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r174    r194:1  a0.0        0x22000504           {ExBSO,A@2,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r175    r195:1  a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L10800                  L10800                
L10776:
(W)     add (1|M0)               r2.0<1>:d     r222.5<0;1,0>:d   64:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r239:1  0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L10800:
        join (8|M0)                          L10816                                
L10816:
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r222.6<0;1,0>:d   1032:w               {$12.src}
(W)     add3 (1|M0)              r4.1<1>:d     r222.2<0;0>:d     r224.0<0;0>:d     4096:w              
(W)     mov (1|M0)               r36.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r41.0<1>:ud   0x40000000:ud                             
        add3 (8|M0)              r94.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     16384:w              
        add3 (8|M0)              r95.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     16416:w              
(W)     shl (1|M0)               r5.0<1>:d     r4.1<0;1,0>:d     2:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r150.0<1>:d   r4.1<0;1,0>:d     8:w               {Compacted}
(W)     or (1|M0)                r151.0<1>:d   r4.1<0;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,$8.src}
        add (8|M0)               r6.0<1>:d     r5.0<0;1,0>:d     r238.0<1;1,0>:d  {Compacted,I@4}
(W)     or (1|M0)                r152.0<1>:d   r4.1<0;1,0>:d     24:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r4.1<0;1,0>:d     r236.0<1;1,0>:d 
(W)     or (1|M0)                r153.0<1>:d   r4.1<0;1,0>:d     40:w               {Compacted}
(W)     or (1|M0)                r154.0<1>:d   r4.1<0;1,0>:d     48:w               {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
        or (8|M0)                r7.0<1>:d     r6.0<1;1,0>:d     32:w               {Compacted,I@5}
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22804500           {ExBSO,$15} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:d   r150.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r155.0<1>:d   r4.1<0;1,0>:d     56:w               {Compacted}
        add (8|M0)               acc4.0<1>:d   r151.0<0;1,0>:d   r236.0<1;1,0>:d 
        send.ugm (8|M0)          r20      r7      null:0  a0.0        0x22804500           {ExBSO,A@4,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc6.0<1>:d   r152.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     mov (8|M0)               r148.0<1>:ud  0x0:ud                             
(W)     or (1|M0)                r156.0<1>:d   r4.1<0;1,0>:d     72:w               {Compacted}
        shl (8|M0)               r163.0<1>:d   acc0.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r157.0<1>:d   r4.1<0;1,0>:d     80:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r153.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r158.0<1>:d   r4.1<0;1,0>:d     88:w               {Compacted}
        add (8|M0)               r168.0<1>:d   r154.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$4.src}
        shl (8|M0)               r164.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc2.0<1>:d   r155.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r165.0<1>:d   acc4.0<1;1,0>:d   2:w               {$15.src}
(W)     or (1|M0)                r159.0<1>:d   r4.1<0;1,0>:d     104:w               {Compacted}
        shl (8|M0)               r166.0<1>:d   acc6.0<1;1,0>:d   2:w               {$1.src}
(W)     or (1|M0)                r160.0<1>:d   r4.1<0;1,0>:d     112:w               {Compacted}
        add (8|M0)               r170.0<1>:d   r156.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$10.src}
        or (8|M0)                r182.0<1>:d   r163.0<1;1,0>:d   128:w               {Compacted,$2.src}
(W)     or (1|M0)                r161.0<1>:d   r4.1<0;1,0>:d     120:w               {Compacted}
        add (8|M0)               r171.0<1>:d   r157.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$11.src}
        shl (8|M0)               r167.0<1>:d   acc0.0<1;1,0>:d   2:w               {$3.src}
        add (8|M0)               acc0.0<1>:d   r158.0<0;1,0>:d   r236.0<1;1,0>:d 
        shl (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r169.0<1>:d   acc2.0<1;1,0>:d   2:w               {$6.src}
        or (8|M0)                r187.0<1>:d   r163.0<1;1,0>:d   256:w               {Compacted,$7.src}
        add (8|M0)               acc2.0<1>:d   r159.0<0;1,0>:d   r236.0<1;1,0>:d 
        add (8|M0)               acc4.0<1>:d   r160.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   2:w               {Compacted,I@7}
        add (8|M0)               acc6.0<1>:d   r161.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   2:w               {Compacted,I@7}
        shl (8|M0)               r172.0<1>:d   acc0.0<1;1,0>:d   2:w               {$0.src}
        or (8|M0)                r192.0<1>:d   r163.0<1;1,0>:d   384:w               {Compacted,$5.src}
        shl (8|M0)               r173.0<1>:d   acc2.0<1;1,0>:d   2:w               {$13.src}
        shl (8|M0)               r174.0<1>:d   acc4.0<1;1,0>:d   2:w              
        shl (8|M0)               r175.0<1>:d   acc6.0<1;1,0>:d   2:w              
(W)     mul (1|M0)               r8.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
(W)     rndz (1|M0)              r28.0<1>:f    r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mad (1|M0)               r30.0<1>:f    -r3.0<0;0>:f      r222.3<0;0>:f     r28.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r32.0<1>:f    r28.0<0;1,0>:f                   {$12}
(W)     mad (1|M0)               r31.0<1>:f    r30.0<0;0>:f      r222.4<0;0>:f     r28.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               r28.1<1>:f    r31.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r32.1<1>:f    r28.1<0;1,0>:f                   {@1,$14}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mul (1|M0)               r33.0<1>:f    r32.0<0;1,0>:f    r32.1<0;1,0>:f   {Compacted,$12.dst}
(W)     add (1|M0)               r34.0<1>:f    r33.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f0.0   r35.0<1>:d    r34.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r34.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f0.1   null<1>:ud    r35.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f0.0) sel (1|M0)              r37.0<1>:f    r36.0<0;1,0>:f    1.0:f              
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r35.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f0.0   null<1>:f     r3.0<0;1,0>:f     105.0:f              
(W&~f0.1) sel (1|M0)             r38.0<1>:f    r37.0<0;1,0>:f    0x2F800000:f               {F@2}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted,F@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:f     r3.0<0;1,0>:f     -105.0:f               {A@1}
(W)     mul (1|M0)               r39.0<1>:f    r34.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted}
(W)     math.inv (1|M0)          r40.0<1>:f    r39.0<0;1,0>:f                   {@1,$2}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r41.0<0;1,0>:f    r34.0<0;1,0>:f  
(W)     mul (1|M0)               r42.0<1>:f    r40.0<0;1,0>:f    2.0:f               {Compacted,$2.dst}
(W)     mul (1|M0)               r43.0<1>:f    r42.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted,F@1}
(W&~f0.1) sel (1|M0)             r44.0<1>:f    r43.0<0;1,0>:f    1.0:f               {F@1}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r223.0<1;1,0>:w   0:w               {F@1}
(W&~f0.0) sel (1|M0)             r45.0<1>:f    r44.0<0;1,0>:f    2.0:f              
(W&~f1.0) sel (1|M0)             r48.0<1>:f    r45.0<0;1,0>:f    0.0:f               {F@1}
        sync.nop                             null                             {Compacted,$15.dst}
        mad (8|M0)               r49.0<1>:f    r12.0<1;0>:f      r226.0<1;0>:f     r48.0<0>:f       {Compacted,F@1}
        mad (8|M0)               r52.0<1>:f    r13.0<1;0>:f      r227.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r14.0<1;0>:f      r225.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r15.0<1;0>:f      r228.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r230.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r17.0<1;0>:f      r246.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r18.0<1;0>:f      r232.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r19.0<1;0>:f      r233.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r20.0<1;0>:f      r231.0<1;0>:f     r48.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r65.0<1>:f    r21.0<1;0>:f      r234.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r22.0<1;0>:f      r229.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r23.0<1;0>:f      r235.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r24.0<1;0>:f      r247.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r25.0<1;0>:f      r250.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r26.0<1;0>:f      r244.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r27.0<1;0>:f      r245.0<1;0>:f     r48.0<0>:f       {Compacted}
        mov (8|M0)               r78.0<1>:ud   r49.0<1;1,0>:ud                 
        mov (8|M0)               r79.0<1>:ud   r52.0<1;1,0>:ud                 
        mov (8|M0)               r80.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r84.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r85.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r87.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r88.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r89.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r6      r78:8   a0.0        0x22004504           {ExBSO,A@1,$3} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               acc4.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r7      r86:8   a0.0        0x22004504           {ExBSO,A@4,$4} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r53.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc7.0<1>:f   r77.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r57.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r49.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r73.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mad (8|M0)               acc5.0<1>:f   acc7.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               r148.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     mov (4|M0)               r162.0<1>:ud  r148.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r176.0<1>:f   r148.0<1;1,0>:f   r162.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r196.0<1>:f   r176.0<0;1,0>:f   r176.2<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r196.1<1>:f   r176.1<0;1,0>:f   r176.3<0;1,0>:f 
(W)     add (1|M0)               r240.0<1>:f   r196.0<0;1,0>:f   r196.1<0;1,0>:f  {Compacted,F@1}
        send.ugm (8|M0)          r96      r94     null:0  a0.0        0x22804500           {ExBSO,$6} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r104     r95     null:0  a0.0        0x22804500           {ExBSO,$7} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r177.0<1>:f   r49.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$6.dst}
        mul (8|M0)               r178.0<1>:f   r52.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r179.0<1>:f   r53.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r180.0<1>:f   r54.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r181.0<1>:f   r56.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r163    r177:1  a0.0        0x22000504           {ExBSO,A@5,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r183.0<1>:f   r57.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r164    r178:1  a0.0        0x22000504           {ExBSO,A@5,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r184.0<1>:f   r60.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r165    r179:1  a0.0        0x22000504           {ExBSO,A@5,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r185.0<1>:f   r61.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r166    r180:1  a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r186.0<1>:f   r64.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$7.dst}
        send.ugm (8|M0)          null     r182    r181:1  a0.0        0x22000504           {ExBSO,A@5,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r188.0<1>:f   r65.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r167    r183:1  a0.0        0x22000504           {ExBSO,A@5,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r189.0<1>:f   r68.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r168    r184:1  a0.0        0x22000504           {ExBSO,A@5,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r190.0<1>:f   r69.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r169    r185:1  a0.0        0x22000504           {ExBSO,A@5,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r191.0<1>:f   r72.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r187    r186:1  a0.0        0x22000504           {ExBSO,A@5,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r193.0<1>:f   r73.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r170    r188:1  a0.0        0x22000504           {ExBSO,A@5,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r194.0<1>:f   r76.0<1;1,0>:f    r110.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r171    r189:1  a0.0        0x22000504           {ExBSO,A@5,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r195.0<1>:f   r77.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r172    r190:1  a0.0        0x22000504           {ExBSO,A@5,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r192    r191:1  a0.0        0x22000504           {ExBSO,A@4,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r173    r193:1  a0.0        0x22000504           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r174    r194:1  a0.0        0x22000504           {ExBSO,A@2,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r175    r195:1  a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13056                  L13056                
L13032:
(W)     add (1|M0)               r2.0<1>:d     r222.5<0;1,0>:d   128:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r240:1  0x0            0x02008504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13056:
        join (8|M0)                          L13072                                
L13072:
(W)     mov (1|M0)               a0.0<1>:ud    r4.0<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r2.0<1>:ud    r222.6<0;1,0>:d   1036:w               {$8.src}
(W)     add3 (1|M0)              r4.0<1>:d     r222.2<0;0>:d     r224.0<0;0>:d     6144:w              
(W)     mov (1|M0)               r36.0<1>:ud   0x4F800000:ud                             
(W)     mov (1|M0)               r41.0<1>:ud   0x40000000:ud                             
        add3 (8|M0)              r94.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     24576:w              
        add3 (8|M0)              r95.0<1>:d    r224.1<0;0>:d     r238.0<1;0>:d     24608:w              
(W)     shl (1|M0)               r5.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@5}
(W)     send.ugm (1|M0)          r3       r2      null:0  a0.0        0x22108500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r3.3<0;1,0>:d                    {A@1}
(W)     or (1|M0)                r150.0<1>:d   r4.0<0;1,0>:d     8:w               {Compacted}
(W)     or (1|M0)                r151.0<1>:d   r4.0<0;1,0>:d     16:w               {Compacted}
        sync.nop                             null                             {Compacted,$3.src}
        add (8|M0)               r6.0<1>:d     r5.0<0;1,0>:d     r238.0<1;1,0>:d  {Compacted,I@4}
(W)     or (1|M0)                r152.0<1>:d   r4.0<0;1,0>:d     24:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r4.0<0;1,0>:d     r236.0<1;1,0>:d 
(W)     or (1|M0)                r153.0<1>:d   r4.0<0;1,0>:d     40:w               {Compacted}
(W)     or (1|M0)                r154.0<1>:d   r4.0<0;1,0>:d     48:w               {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
        or (8|M0)                r7.0<1>:d     r6.0<1;1,0>:d     32:w               {Compacted,I@5}
        send.ugm (8|M0)          r12      r6      null:0  a0.0        0x22804500           {ExBSO,$10} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc2.0<1>:d   r150.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r155.0<1>:d   r4.0<0;1,0>:d     56:w               {Compacted}
        add (8|M0)               acc4.0<1>:d   r151.0<0;1,0>:d   r236.0<1;1,0>:d 
        send.ugm (8|M0)          r20      r7      null:0  a0.0        0x22804500           {ExBSO,A@4,$11} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        add (8|M0)               acc6.0<1>:d   r152.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     mov (8|M0)               r148.0<1>:ud  0x0:ud                             
(W)     or (1|M0)                r156.0<1>:d   r4.0<0;1,0>:d     72:w               {Compacted}
        shl (8|M0)               r163.0<1>:d   acc0.0<1;1,0>:d   2:w              
(W)     or (1|M0)                r157.0<1>:d   r4.0<0;1,0>:d     80:w               {Compacted}
        add (8|M0)               acc0.0<1>:d   r153.0<0;1,0>:d   r236.0<1;1,0>:d 
(W)     or (1|M0)                r158.0<1>:d   r4.0<0;1,0>:d     88:w               {Compacted}
        add (8|M0)               r168.0<1>:d   r154.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$15.src}
        shl (8|M0)               r164.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               acc2.0<1>:d   r155.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r165.0<1>:d   acc4.0<1;1,0>:d   2:w               {$10.src}
(W)     or (1|M0)                r159.0<1>:d   r4.0<0;1,0>:d     104:w               {Compacted}
        shl (8|M0)               r166.0<1>:d   acc6.0<1;1,0>:d   2:w               {$11.src}
(W)     or (1|M0)                r160.0<1>:d   r4.0<0;1,0>:d     112:w               {Compacted}
        add (8|M0)               r170.0<1>:d   r156.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$6.src}
        or (8|M0)                r182.0<1>:d   r163.0<1;1,0>:d   128:w               {Compacted,$12.src}
(W)     or (1|M0)                r161.0<1>:d   r4.0<0;1,0>:d     120:w               {Compacted}
        add (8|M0)               r171.0<1>:d   r157.0<0;1,0>:d   r236.0<1;1,0>:d  {Compacted,$7.src}
        shl (8|M0)               r167.0<1>:d   acc0.0<1;1,0>:d   2:w               {$14.src}
        add (8|M0)               acc0.0<1>:d   r158.0<0;1,0>:d   r236.0<1;1,0>:d 
        shl (8|M0)               r168.0<1>:d   r168.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r169.0<1>:d   acc2.0<1;1,0>:d   2:w               {$1.src}
        or (8|M0)                r187.0<1>:d   r163.0<1;1,0>:d   256:w               {Compacted,$2.src}
        add (8|M0)               acc2.0<1>:d   r159.0<0;1,0>:d   r236.0<1;1,0>:d 
        add (8|M0)               acc4.0<1>:d   r160.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r170.0<1>:d   r170.0<1;1,0>:d   2:w               {Compacted,I@7}
        add (8|M0)               acc6.0<1>:d   r161.0<0;1,0>:d   r236.0<1;1,0>:d  {I@7}
        shl (8|M0)               r171.0<1>:d   r171.0<1;1,0>:d   2:w               {Compacted,I@7}
        shl (8|M0)               r172.0<1>:d   acc0.0<1;1,0>:d   2:w               {$0.src}
        or (8|M0)                r192.0<1>:d   r163.0<1;1,0>:d   384:w               {Compacted,$5.src}
        shl (8|M0)               r173.0<1>:d   acc2.0<1;1,0>:d   2:w               {$13.src}
        shl (8|M0)               r174.0<1>:d   acc4.0<1;1,0>:d   2:w              
        shl (8|M0)               r175.0<1>:d   acc6.0<1;1,0>:d   2:w              
(W)     mul (1|M0)               r8.0<1>:f     r3.0<0;1,0>:f     -1.442695e+00:f              
(W)     rndz (1|M0)              r28.0<1>:f    r8.0<0;1,0>:f                    {Compacted,F@1}
(W)     mad (1|M0)               r30.0<1>:f    -r3.0<0;0>:f      r222.3<0;0>:f     r28.0<0>:f       {F@1}
(W)     math.exp (1|M0)          r32.0<1>:f    r28.0<0;1,0>:f                   {$8}
(W)     mad (1|M0)               r31.0<1>:f    r30.0<0;0>:f      r222.4<0;0>:f     r28.0<0>:f       {Compacted,F@1}
(W)     mul (1|M0)               r28.1<1>:f    r31.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r32.1<1>:f    r28.1<0;1,0>:f                   {@1,$9}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mul (1|M0)               r33.0<1>:f    r32.0<0;1,0>:f    r32.1<0;1,0>:f   {Compacted,$8.dst}
(W)     add (1|M0)               r34.0<1>:f    r33.0<0;1,0>:f    1.0:f               {Compacted,F@1}
(W)     and (1|M0)    (eq)f0.1   r35.0<1>:d    r34.0<0;1,0>:d    2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.0   null<1>:d     r34.0<0;1,0>:d    8388607:d              
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r35.0<0;1,0>:ud   0x64000000:ud              {I@2}
(W&f0.1) sel (1|M0)              r37.0<1>:f    r36.0<0;1,0>:f    1.0:f              
(W&~f0.0) cmp (1|M0)  (eq)f0.0   null<1>:d     r35.0<0;1,0>:d    0:w              
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r3.0<0;1,0>:f     105.0:f              
(W&~f1.0) sel (1|M0)             r38.0<1>:f    r37.0<0;1,0>:f    0x2F800000:f               {F@2}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted,F@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r3.0<0;1,0>:f     -105.0:f               {A@1}
(W)     mul (1|M0)               r39.0<1>:f    r34.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted}
(W)     math.inv (1|M0)          r40.0<1>:f    r39.0<0;1,0>:f                   {@1,$12}
(W&f1.0) cmp (1|M0)   (eq)f1.0   null<1>:f     r41.0<0;1,0>:f    r34.0<0;1,0>:f  
(W)     mul (1|M0)               r42.0<1>:f    r40.0<0;1,0>:f    2.0:f               {Compacted,$12.dst}
(W)     mul (1|M0)               r43.0<1>:f    r42.0<0;1,0>:f    r38.0<0;1,0>:f   {Compacted,F@1}
(W&~f1.0) sel (1|M0)             r44.0<1>:f    r43.0<0;1,0>:f    1.0:f               {F@1}
(W&~f0.1) sel (1|M0)             r45.0<1>:f    r44.0<0;1,0>:f    2.0:f               {F@1}
(W&~f0.0) sel (1|M0)             r48.0<1>:f    r45.0<0;1,0>:f    0.0:f               {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r223.0<1;1,0>:w   0:w               {F@1}
        mad (8|M0)               r49.0<1>:f    r12.0<1;0>:f      r226.0<1;0>:f     r48.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r52.0<1>:f    r13.0<1;0>:f      r227.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r53.0<1>:f    r14.0<1;0>:f      r225.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r15.0<1;0>:f      r228.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r16.0<1;0>:f      r230.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r17.0<1;0>:f      r246.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r60.0<1>:f    r18.0<1;0>:f      r232.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r61.0<1>:f    r19.0<1;0>:f      r233.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r20.0<1;0>:f      r231.0<1;0>:f     r48.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r65.0<1>:f    r21.0<1;0>:f      r234.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r22.0<1;0>:f      r229.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r23.0<1;0>:f      r235.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r24.0<1;0>:f      r247.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r25.0<1;0>:f      r250.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r26.0<1;0>:f      r244.0<1;0>:f     r48.0<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r27.0<1;0>:f      r245.0<1;0>:f     r48.0<0>:f       {Compacted}
        mov (8|M0)               r78.0<1>:ud   r49.0<1;1,0>:ud                 
        mov (8|M0)               r79.0<1>:ud   r52.0<1;1,0>:ud                 
        mov (8|M0)               r80.0<1>:f    r53.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r81.0<1>:f    r54.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r82.0<1>:f    r56.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r83.0<1>:f    r57.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r84.0<1>:f    r60.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r85.0<1>:f    r61.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r86.0<1>:f    r64.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r87.0<1>:f    r65.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r88.0<1>:f    r68.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r89.0<1>:f    r69.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r90.0<1>:f    r72.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r91.0<1>:f    r73.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r92.0<1>:f    r76.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r93.0<1>:f    r77.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r6      r78:8   a0.0        0x22004504           {ExBSO,A@1,$14} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
        mul (8|M0)               acc4.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc5.0<1>:f   r61.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc6.0<1>:f   r69.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted}
        send.ugm (8|M0)          null     r7      r86:8   a0.0        0x22004504           {ExBSO,A@4,$15} // wr:1+8, rd:0; store.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                    {A@1}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r53.0<1;0>:f      r53.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r60.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc7.0<1>:f   r77.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r68.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r52.0<1;0>:f      r52.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r57.0<1;0>:f      r57.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r76.0<1;0>:f      r76.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r65.0<1;0>:f      r65.0<1>:f      
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r49.0<1;0>:f      r49.0<1>:f      
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r56.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r73.0<1;0>:f      r73.0<1>:f      
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r64.0<1;0>:f      r64.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
        mad (8|M0)               acc5.0<1>:f   acc7.0<1;0>:f     r72.0<1;0>:f      r72.0<1>:f      
        add (8|M0)               acc4.0<1>:f   acc4.0<1;1,0>:f   acc6.0<1;1,0>:f 
        add (8|M0)               r148.0<1>:f   acc4.0<1;1,0>:f   acc5.0<1;1,0>:f 
(W)     mov (4|M0)               r162.0<1>:ud  r148.4<1;1,0>:ud                 {F@1}
(W)     add (4|M0)               r176.0<1>:f   r148.0<1;1,0>:f   r162.0<1;1,0>:f  {I@1}
(W)     add (1|M0)               r196.0<1>:f   r176.0<0;1,0>:f   r176.2<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r196.1<1>:f   r176.1<0;1,0>:f   r176.3<0;1,0>:f 
(W)     add (1|M0)               r241.0<1>:f   r196.0<0;1,0>:f   r196.1<0;1,0>:f  {Compacted,F@1}
        send.ugm (8|M0)          r96      r94     null:0  a0.0        0x22804500           {ExBSO,$1} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
        send.ugm (8|M0)          r104     r95     null:0  a0.0        0x22804500           {ExBSO,$2} // wr:1+0, rd:8; load.ugm.d32x8.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r3.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r177.0<1>:f   r49.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted,$1.dst}
        mul (8|M0)               r178.0<1>:f   r52.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r179.0<1>:f   r53.0<1;1,0>:f    r98.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r180.0<1>:f   r54.0<1;1,0>:f    r99.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r181.0<1>:f   r56.0<1;1,0>:f    r100.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r163    r177:1  a0.0        0x22000504           {ExBSO,A@5,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r183.0<1>:f   r57.0<1;1,0>:f    r101.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r164    r178:1  a0.0        0x22000504           {ExBSO,A@5,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r184.0<1>:f   r60.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r165    r179:1  a0.0        0x22000504           {ExBSO,A@5,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r185.0<1>:f   r61.0<1;1,0>:f    r103.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r166    r180:1  a0.0        0x22000504           {ExBSO,A@5,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r186.0<1>:f   r64.0<1;1,0>:f    r104.0<1;1,0>:f  {Compacted,$2.dst}
        send.ugm (8|M0)          null     r182    r181:1  a0.0        0x22000504           {ExBSO,A@5,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r188.0<1>:f   r65.0<1;1,0>:f    r105.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r167    r183:1  a0.0        0x22000504           {ExBSO,A@5,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r189.0<1>:f   r68.0<1;1,0>:f    r106.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r168    r184:1  a0.0        0x22000504           {ExBSO,A@5,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r190.0<1>:f   r69.0<1;1,0>:f    r107.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r169    r185:1  a0.0        0x22000504           {ExBSO,A@5,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r191.0<1>:f   r72.0<1;1,0>:f    r108.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r187    r186:1  a0.0        0x22000504           {ExBSO,A@5,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r193.0<1>:f   r73.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r170    r188:1  a0.0        0x22000504           {ExBSO,A@5,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r194.0<1>:f   r76.0<1;1,0>:f    r110.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r171    r189:1  a0.0        0x22000504           {ExBSO,A@5,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        mul (8|M0)               r195.0<1>:f   r77.0<1;1,0>:f    r111.0<1;1,0>:f  {Compacted}
        send.ugm (8|M0)          null     r172    r190:1  a0.0        0x22000504           {ExBSO,A@5,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r192    r191:1  a0.0        0x22000504           {ExBSO,A@4,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r173    r193:1  a0.0        0x22000504           {ExBSO,A@3,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r174    r194:1  a0.0        0x22000504           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
        send.ugm (8|M0)          null     r175    r195:1  a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
(~f0.0) goto (8|M0)                          L15304                  L15304                
L15280:
(W)     add (1|M0)               r2.0<1>:d     r222.5<0;1,0>:d   192:w               {Compacted}
(W)     send.slm (1|M0)          null     r2      r241:1  0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15304:
        join (8|M0)                          L15320                                
L15320:
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.slm (1|M0)          r2       r221    null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r4.10<1>:ub   r221.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r222.4<0;1,0>:ub  0x4:uw             
(W)     mov (1|M0)               r5.0<1>:hf    0x1:hf                             
        sync.nop                             null                             {Compacted,$15.src}
(f1.1)  sel (8|M0)               r7.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw              {F@1}
(f0.0)  sel (8|M0)               r6.0<1>:uw    r5.0<0;1,0>:uw    0x0:uw              {$14.src}
        and (8|M0)    (ne)f0.0   null<1>:uw    r6.0<1;1,0>:uw    r7.0<1;1,0>:uw   {I@1}
(~f0.0) goto (8|M0)                          L15848                  L15848                
L15520:
(W)     shl (1|M0)               r2.0<2>:b     r221.8<0;1,0>:b   6:w              
(W)     shl (1|M0)               r26.0<1>:d    r222.0<0;1,0>:d   4:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r3.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r3.0<1>:ud    r2.0<0;1,0>:ub                   {I@3}
(W)     add (1|M0)               r9.0<2>:b     r2.0<0;1,0>:b     32:w              
(W)     or (1|M0)                r28.0<1>:ud   r26.0<0;1,0>:d    r222.5<0;1,0>:d  {I@4}
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0210C500           {A@3,$7} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     mov (1|M0)               r11.0<1>:ud   r9.0<0;1,0>:ub                   {I@2}
(W)     send.slm (1|M0)          r13      r11     null:0  0x0            0x0210C500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     add (1|M0)               r5.0<1>:f     r4.0<0;1,0>:f     0.0:f               {Compacted,$7.dst}
(W)     add (1|M0)               r6.0<1>:f     r5.0<0;1,0>:f     r4.1<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:f     r6.0<0;1,0>:f     r4.2<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r8.0<1>:f     r7.0<0;1,0>:f     r4.3<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r10.0<1>:f    r8.0<0;1,0>:f     r4.4<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r12.0<1>:f    r10.0<0;1,0>:f    r4.5<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r4.6<0;1,0>:f    {Compacted,F@1}
(W)     add (1|M0)               r15.0<1>:f    r14.0<0;1,0>:f    r4.7<0;1,0>:f    {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.dst}
(W)     add (1|M0)               r16.0<1>:f    r15.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r17.0<1>:f    r16.0<0;1,0>:f    r13.1<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r18.0<1>:f    r17.0<0;1,0>:f    r13.2<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r19.0<1>:f    r18.0<0;1,0>:f    r13.3<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r20.0<1>:f    r19.0<0;1,0>:f    r13.4<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r21.0<1>:f    r20.0<0;1,0>:f    r13.5<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r22.0<1>:f    r21.0<0;1,0>:f    r13.6<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r23.0<1>:f    r22.0<0;1,0>:f    r13.7<0;1,0>:f   {Compacted,F@1}
(W)     mul (1|M0)               r24.0<1>:f    r23.0<0;1,0>:f    0x3A000000:f               {Compacted,F@1}
(W)     add (1|M0)               r25.0<1>:f    r24.0<0;1,0>:f    r3.2<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r27.0<1>:f    r25.0<0;1,0>:f                   {@1,$9}
(W)     send.ugm (1|M0)          null     r28     r27:1   a0.0        0x22008504           {ExBSO,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L15848:
        join (8|M0)                          L15864                                
L15864:
(W)     mov (8|M0)               r255.0<1>:f   r221.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L15888:
(W)     mov (16|M0)              null<1>:ud    0x7C6E976D:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA1A937A9:ud                             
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
