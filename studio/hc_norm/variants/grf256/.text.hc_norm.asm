// hc_norm variant grf256: the shipped .cl compiled with -cl-intel-256-GRF-per-thread (ocloc output, not hand-edited). Spills 352 bytes.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r255.2<1>:ud  r255.2<0;0>:ud    r255.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r255    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r255    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r168.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     and (1|M0)               r73.0<1>:ud   r168.5<0;1,0>:ud  0xFFFFFC00:ud              {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r233.1<1>:f   r168.1<0;1,0>:f                  {Compacted,A@1}
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r5.0<0;1,0>:d     0:w               {$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r233.1<0;1,0>:d   r4.12<0;1,0>:uw  {F@1}
(W)     mach (1|M0)              r185.0<1>:d   r233.1<0;1,0>:d   r4.6<0;1,0>:d   
(W)     mov (1|M0)               r73.1<1>:d    r185.0<0;1,0>:d                  {I@1}
(~f1.1) goto (16|M0)                         L424                  L424                
L392:
(W)     mov (1|M0)               r238.0<1>:d   -1:w                              
        goto (16|M0)                         L424                  L768                
L424:
        join (16|M0)                         L768                                
L440:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r237.0<1>:f   r5.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r187.0<1>:f   0xB4C00000:f                               {Compacted}
(W)     mov (1|M0)               r236.0<1>:f   r233.1<0;1,0>:ud                 {Compacted}
(W)     math.inv (1|M0)          r241.0<1>:f   r237.0<0;1,0>:f                  {@3,$3}
(W)     mov (1|M0)               r233.0<1>:ud  r237.0<0;1,0>:f                 
(W)     mov (1|M0)               r232.0<1>:ud  r236.0<0;1,0>:f                  {F@1}
(W)     mad (1|M0)               r247.0<1>:f   r241.0<0;0>:f     r187.0<0;0>:f     r241.0<0>:f      {Compacted,$3.dst}
(W)     add (1|M0)               r232.4<1>:d   r5.0<0;1,0>:d     -r233.0<0;1,0>:d {Compacted,I@2}
(W)     add (1|M0)               r232.5<1>:d   r233.1<0;1,0>:d   -r232.0<0;1,0>:d {I@2}
(W)     mul (1|M0)               r247.1<1>:f   r236.0<0;1,0>:f   r247.0<0;1,0>:f  {Compacted,F@1}
(W)     mov (1|M0)               r221.0<1>:f   r232.4<0;1,0>:ud                 {Compacted,I@2}
(W)     mov (1|M0)               r221.1<1>:f   r232.5<0;1,0>:ud                 {I@1}
(W)     mov (1|M0)               r246.0<1>:ud  r247.1<0;1,0>:f                  {F@3}
(W)     mov (1|M0)               r243.0<1>:f   r246.0<0;1,0>:ud                 {Compacted,I@1}
(W)     mad (1|M0)               r246.1<1>:f   r236.0<0;0>:f     r243.0<0;0>:f     -r237.0<0>:f     {F@1}
(W)     mad (1|M0)               r231.0<1>:f   r221.1<0;0>:f     r243.0<0;0>:f     -r221.0<0>:f     {Compacted}
(W)     add (1|M0)               r230.0<1>:f   r246.1<0;1,0>:f   r231.0<0;1,0>:f  {Compacted,F@1}
(W)     mul (1|M0)               r253.0<1>:f   r247.0<0;1,0>:f   r230.0<0;1,0>:f  {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r229.0<1>:ud  r253.0<0;1,0>:f                  {A@1}
(W)     add (1|M0)               r239.0<1>:d   r229.0<0;1,0>:d   r246.0<0;1,0>:d  {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r239.0<0;1,0>:d   r5.0<0;1,0>:uw   {Compacted,I@1}
(W)     mach (1|M0)              r240.0<1>:d   r239.0<0;1,0>:d   r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r228.0<1>:d   r233.1<0;1,0>:d   -r240.0<0;1,0>:d {Compacted,I@1}
(W)     cmp (1|M0)    (lt)f1.0   null<1>:ud    r228.0<0;1,0>:ud  r5.0<0;1,0>:ud   {I@1}
(W&~f1.0) sel (1|M0)             r227.0<1>:d   r5.0<0;1,0>:d     0:w              
(W)     add3 (1|M0)              r238.0<1>:d   r233.1<0;0>:d     -r240.0<0;0>:d    -r227.0<0>:d     {I@1}
L768:
        join (16|M0)                         L784                                
L784:
(W)     mul (1|M0)               acc0.0<1>:ud  r238.0<0;1,0>:ud  r4.12<0;1,0>:uw  {I@2}
        mov (16|M0)              r6.0<1>:d     r1.0<1;1,0>:uw                   {$0.dst}
(W)     mach (1|M0)              r113.0<1>:ud  r238.0<0;1,0>:ud  r4.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r248.0<1>:d   r73.1<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r250.0<1>:ud  r73.1<0;1,0>:ud   30:w              
        add (16|M0)              r222.0<1>:d   r6.0<1;1,0>:d     1920:w               {Compacted,I@4}
(W)     mov (1|M0)               r112.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r226.0<1>:d   r113.0<0;1,0>:d   2:w               {Compacted,I@5}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r222.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@3}
(W)     shl (1|M0)               r255.0<1>:d   r112.0<0;1,0>:d   2:w               {Compacted,I@3}
(W)     shr (1|M0)               r252.0<1>:ud  r112.0<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r254.0<1>:ud  r255.0<0;1,0>:ud  r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r249.0<1>:d   r226.0<0;1,0>:d   r252.0<0;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r225.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     subb (1|M0)              r169.0<1>:ud  r254.0<0;1,0>:ud  r248.0<0;1,0>:ud {AccWrEn,I@3}
(W)     add3 (1|M0)              r251.0<1>:ud  r225.0<0;0>:ud    r249.0<0;0>:ud    r4.3<0>:ud       {I@2}
(W)     mov (1|M0)               r224.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r73.2<1>:ud   -r224.0<0;0>:ud   r251.0<0;0>:ud    -r250.0<0>:ud    {I@1}
(f0.0)  goto (16|M0)                         L1064                  L1064                
L1024:
        mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted}
        mov (16|M0)              r2.0<1>:d     r6.0<1;1,0>:d                    {$1.dst}
        goto (16|M0)                         L1064                  L4008                
L1064:
        join (16|M0)                         L4008                                
L1080:
        mov (16|M0)              r2.0<1>:d     r6.0<1;1,0>:d                    {$1.dst}
        mov (16|M0)              r8.0<1>:f     0.0:f                               {Compacted}
L1104:
        add (16|M0)              r140.0<1>:d   r73.1<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
        add3 (16|M0)             r142.0<1>:d   r73.1<0;0>:d      r2.0<1;0>:d       128:w              
        add3 (16|M0)             r144.0<1>:d   r73.1<0;0>:d      r2.0<1;0>:d       256:w              
        shl (16|M0)              r166.0<1>:d   r140.0<1;1,0>:d   2:w               {Compacted,I@3}
        shl (16|M0)              r206.0<1>:d   r142.0<1;1,0>:d   2:w               {Compacted,I@3}
        shl (16|M0)              r216.0<1>:d   r144.0<1;1,0>:d   2:w               {Compacted,I@3}
        addc (8|M0)              r188.0<1>:ud  r166.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (16|M0)             r148.0<1>:d   r73.1<0;0>:d      r2.0<1;0>:d       384:w              
        add3 (16|M0)             r150.0<1>:d   r73.1<0;0>:d      r2.0<1;0>:d       512:w              
        mov (8|M0)               r190.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r189.0<1>:ud  r167.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r220.0<1>:d   r148.0<1;1,0>:d   2:w               {Compacted,I@4}
        shl (16|M0)              r222.0<1>:d   r150.0<1;1,0>:d   2:w               {Compacted,I@4}
        mov (8|M8)               r139.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r202.0<1>:ud  r206.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r32.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       640:w              
        add3 (16|M0)             r44.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       768:w              
        mov (8|M0)               r192.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r203.0<1>:ud  r207.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r224.0<1>:d   r32.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r226.0<1>:d   r44.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r146.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r208.0<1>:ud  r216.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r34.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       896:w              
        add3 (16|M0)             r26.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1024:w              
        mov (8|M0)               r196.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r209.0<1>:ud  r217.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r230.0<1>:d   r34.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r236.0<1>:d   r26.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r147.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r212.0<1>:ud  r220.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r16.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1152:w              
        add3 (16|M0)             r12.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1280:w              
        mov (8|M0)               r198.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r213.0<1>:ud  r221.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r244.0<1>:d   r16.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r60.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r152.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r214.0<1>:ud  r222.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r140.0<1>:ud  r140.0<1;1,0>:ud  30:w              
        shr (16|M0)              r148.0<1>:ud  r148.0<1;1,0>:ud  30:w              
        mov (8|M0)               r206.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r215.0<1>:ud  r223.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r142.0<1>:ud  r142.0<1;1,0>:ud  30:w              
        add3 (8|M0)              r135.1<2>:ud  r190.0<1;0>:ud    r140.0<1;0>:ud    r4.1<0>:ud       {I@5}
        add3 (8|M8)              r137.1<2>:ud  r139.0<1;0>:ud    r141.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M8)               r153.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r48.0<1>:ud   r224.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r14.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1408:w              
        mov (8|M0)               r135.0<2>:d   r188.0<1;1,0>:d                 
        mov (8|M8)               r137.0<2>:d   r189.0<1;1,0>:d                 
        mov (8|M0)               r216.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r49.0<1>:ud   r225.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r123.1<2>:ud  r198.0<1;0>:ud    r148.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M0)               r123.0<2>:d   r212.0<1;1,0>:d                 
        shr (16|M0)              r144.0<1>:ud  r144.0<1;1,0>:ud  30:w              
        mov (8|M8)               r155.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r46.0<1>:ud   r226.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r131.1<2>:ud  r192.0<1;0>:ud    r142.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M8)              r133.1<2>:ud  r146.0<1;0>:ud    r143.0<1;0>:ud    r4.1<0>:ud      
        send.ugm (16|M0)         r10      r135    null:0  0x0            0x08200580           {A@7,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r47.0<1>:ud   r227.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r58.0<1>:d    r14.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r131.0<2>:d   r202.0<1;1,0>:d                 
        mov (8|M8)               r133.0<2>:d   r203.0<1;1,0>:d                 
        mov (8|M8)               r157.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r38.0<1>:ud   r230.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r127.1<2>:ud  r196.0<1;0>:ud    r144.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M8)              r129.1<2>:ud  r147.0<1;0>:ud    r145.0<1;0>:ud    r4.1<0>:ud      
        send.ugm (16|M0)         r18      r131    null:0  0x0            0x08200580           {A@5,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r52.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r39.0<1>:ud   r231.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r127.0<2>:d   r208.0<1;1,0>:d                 
        mov (8|M8)               r129.0<2>:d   r209.0<1;1,0>:d                 
        add3 (16|M0)             r20.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1536:w              
        mov (8|M8)               r161.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r236.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r150.0<1>:ud  r150.0<1;1,0>:ud  30:w              
        add3 (8|M8)              r125.1<2>:ud  r152.0<1;0>:ud    r149.0<1;0>:ud    r4.1<0>:ud      
        send.ugm (16|M0)         r24      r127    null:0  0x0            0x08200580           {A@6,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r50.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r237.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r125.0<2>:d   r213.0<1;1,0>:d                 
        shl (16|M0)              r254.0<1>:d   r20.0<1;1,0>:d    2:w               {Compacted,I@7}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        mov (8|M8)               r162.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r244.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r119.1<2>:ud  r206.0<1;0>:ud    r150.0<1;0>:ud    r4.1<0>:ud       {I@7}
        add3 (8|M8)              r121.1<2>:ud  r153.0<1;0>:ud    r151.0<1;0>:ud    r4.1<0>:ud      
        send.ugm (16|M0)         r28      r123    null:0  0x0            0x08200580           {A@7,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r54.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r245.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r119.0<2>:d   r214.0<1;1,0>:d                 
        mov (8|M8)               r121.0<2>:d   r215.0<1;1,0>:d                 
        add3 (8|M0)              r115.1<2>:ud  r216.0<1;0>:ud    r32.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r117.1<2>:ud  r155.0<1;0>:ud    r33.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r156.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r60.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r44.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        add3 (16|M0)             r32.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1664:w              
        mov (8|M0)               r212.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r61.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r40      r119    null:0  0x0            0x08200580           {A@7,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r115.0<2>:d   r48.0<1;1,0>:d                  
        mov (8|M8)               r117.0<2>:d   r49.0<1;1,0>:d                  
        mov (8|M8)               r154.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r58.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r90.1<2>:ud   r56.0<1;0>:ud     r44.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r92.1<2>:ud   r157.0<1;0>:ud    r45.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r200.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r59.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r252.0<1>:d   r32.0<1;1,0>:d    2:w               {Compacted}
        send.ugm (16|M0)         r48      r115    null:0  0x0            0x08200580           {A@7,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r148.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r218.0<1>:ud  r254.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r90.0<2>:d    r46.0<1;1,0>:d                  
        mov (8|M8)               r92.0<2>:d    r47.0<1;1,0>:d                  
        shr (16|M0)              r26.0<1>:ud   r26.0<1;1,0>:ud   30:w              
        mov (8|M0)               r194.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r219.0<1>:ud  r255.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r86.1<2>:ud   r52.0<1;0>:ud     r34.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M8)              r88.1<2>:ud   r161.0<1;0>:ud    r35.0<1;0>:ud     r4.1<0>:ud      
        send.ugm (16|M0)         r94      r90     null:0  0x0            0x08200580           {A@6,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r140.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r210.0<1>:ud  r252.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r86.0<2>:d    r38.0<1;1,0>:d                  
        mov (8|M8)               r88.0<2>:d    r39.0<1;1,0>:d                  
        add3 (16|M0)             r34.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1792:w              
        shr (16|M0)              r16.0<1>:ud   r16.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r82.1<2>:ud   r50.0<1;0>:ud     r26.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r84.1<2>:ud   r162.0<1;0>:ud    r27.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r186.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r90      r86     null:0  0x0            0x08200580           {A@6,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r82.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r84.0<2>:d    r31.0<1;1,0>:d                  
        addc (8|M8)              r211.0<1>:ud  r253.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r250.0<1>:d   r34.0<1;1,0>:d    2:w               {Compacted,I@7}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r78.1<2>:ud   r54.0<1;0>:ud     r16.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r80.1<2>:ud   r156.0<1;0>:ud    r17.0<1;0>:ud     r4.1<0>:ud      
        send.ugm (16|M0)         r71      r82     null:0  0x0            0x08200580           {A@6,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r136.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        mov (8|M0)               r78.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r80.0<2>:d    r23.0<1;1,0>:d                  
        addc (8|M0)              r204.0<1>:ud  r250.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        add3 (16|M0)             r146.0<1>:d   r73.1<0;0>:d      r2.0<1;0>:d       1920:w              
        shr (16|M0)              r14.0<1>:ud   r14.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r74.1<2>:ud   r212.0<1;0>:ud    r12.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r76.1<2>:ud   r154.0<1;0>:ud    r13.0<1;0>:ud     r4.1<0>:ud      
        send.ugm (16|M0)         r69      r78     null:0  0x0            0x08200580           {A@6,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r74.0<2>:d    r36.0<1;1,0>:d                  
        mov (8|M8)               r76.0<2>:d    r37.0<1;1,0>:d                  
        mov (8|M0)               r158.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r205.0<1>:ud  r251.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r246.0<1>:d   r146.0<1;1,0>:d   2:w               {Compacted,I@7}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r65.1<2>:ud   r200.0<1;0>:ud    r14.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r67.1<2>:ud   r148.0<1;0>:ud    r15.0<1;0>:ud     r4.1<0>:ud      
        send.ugm (16|M0)         r248     r74     null:0  0x0            0x08200580           {A@7,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r65.0<2>:d    r42.0<1;1,0>:d                  
        mov (8|M8)               r67.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M8)               r126.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        addc (8|M0)              r184.0<1>:ud  r246.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        shr (16|M0)              r32.0<1>:ud   r32.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r61.1<2>:ud   r194.0<1;0>:ud    r20.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r63.1<2>:ud   r140.0<1;0>:ud    r21.0<1;0>:ud     r4.1<0>:ud      
        send.ugm (16|M0)         r242     r65     null:0  0x0            0x08200580           {A@6,$15} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r61.0<2>:d    r218.0<1;1,0>:d                 
        mov (8|M8)               r63.0<2>:d    r219.0<1;1,0>:d                 
        mov (8|M0)               r150.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        shr (16|M0)              r34.0<1>:ud   r34.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r50.1<2>:ud   r186.0<1;0>:ud    r32.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r52.1<2>:ud   r136.0<1;0>:ud    r33.0<1;0>:ud     r4.1<0>:ud      
        addc (8|M8)              r185.0<1>:ud  r247.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r240     r61     null:0  0x0            0x08200580           {A@6,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r50.0<2>:d    r210.0<1;1,0>:d                 
        mov (8|M8)               r52.0<2>:d    r211.0<1;1,0>:d                 
        shr (16|M0)              r146.0<1>:ud  r146.0<1;1,0>:ud  30:w              
        add3 (8|M0)              r42.1<2>:ud   r158.0<1;0>:ud    r34.0<1;0>:ud     r4.1<0>:ud       {I@7}
        add3 (8|M8)              r44.1<2>:ud   r126.0<1;0>:ud    r35.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r125.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r238     r50     null:0  0x0            0x08200580           {A@5,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r42.0<2>:d    r204.0<1;1,0>:d                 
        mov (8|M8)               r44.0<2>:d    r205.0<1;1,0>:d                 
        add3 (8|M0)              r30.1<2>:ud   r150.0<1;0>:ud    r146.0<1;0>:ud    r4.1<0>:ud       {I@6}
        add3 (8|M8)              r32.1<2>:ud   r125.0<1;0>:ud    r147.0<1;0>:ud    r4.1<0>:ud       {I@4}
        mov (8|M0)               r30.0<2>:d    r184.0<1;1,0>:d                 
        mov (8|M8)               r32.0<2>:d    r185.0<1;1,0>:d                 
        send.ugm (16|M0)         r234     r42     null:0  0x0            0x08200580           {A@5,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       r10.0<1;0>:f      r10.0<1>:f       {Compacted,F@1}
        send.ugm (16|M0)         r228     r30     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        add (16|M0)              r100.0<1>:d   r2.0<1;1,0>:d     3968:w              
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r18.0<1;0>:f      r18.0<1>:f       {$5.dst}
        add (16|M0)              r176.0<1>:d   r2.0<1;1,0>:d     2048:w              
        cmp (16|M0)   (lt)f1.0   null<1>:d     r100.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r24.0<1>:f       {$6.dst}
        mov (16|M0)              r2.0<1>:f     r176.0<1;1,0>:f                  {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r28.0<1>:f       {$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r40.0<1>:f       {$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r48.0<1>:f       {$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r94.0<1>:f       {$10.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r90.0<1>:f       {$11.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r71.0<1;0>:f      r71.0<1>:f       {$12.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r69.0<1;0>:f      r69.0<1>:f       {$13.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r248.0<1;0>:f     r248.0<1>:f      {$14.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r242.0<1;0>:f     r242.0<1>:f      {$15.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r240.0<1;0>:f     r240.0<1>:f      {$0.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r238.0<1;0>:f     r238.0<1>:f      {$2.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r234.0<1;0>:f     r234.0<1>:f      {$3.dst}
        mad (16|M0)              r8.0<1>:f     acc0.0<1;0>:f     r228.0<1;0>:f     r228.0<1>:f      {$4.dst}
(~f1.0) goto (16|M0)                         L4008                  L4008                
L3984:
        mov (16|M0)              r2.0<1>:f     r176.0<1;1,0>:f                  {Compacted}
(W)     jmpi                                 L1104                                
L4008:
        join (16|M0)                         L4024                                
L4024:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {F@1}
(~f0.1) goto (16|M0)                         L4256                  L4256                
L4056:
        add (16|M0)              r20.0<1>:d    r73.1<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted,$1.dst}
        shl (16|M0)              r174.0<1>:d   r20.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (16|M0)              r20.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        cmp (16|M0)   (lt)f1.1   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@3}
        addc (8|M0)              r152.0<1>:ud  r174.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r194.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r153.0<1>:ud  r175.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r246.1<2>:ud  r194.0<1;0>:ud    r20.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r193.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r246.0<2>:d   r152.0<1;1,0>:d                 
        add3 (8|M8)              r248.1<2>:ud  r193.0<1;0>:ud    r21.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r248.0<2>:d   r153.0<1;1,0>:d                 
        send.ugm (16|M0)         r160     r246    null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mad (16|M0)              r8.0<1>:f     r8.0<1;0>:f       r160.0<1;0>:f     r160.0<1>:f      {Compacted,$5.dst}
(f1.1)  goto.b (16|M0)                       L4256                  L4056                
L4256:
        join (16|M0)                         L4272                                
L4272:
(W)     mov (16|M0)              r127.0<1>:ud  0x0:ud                             
        mov (16|M0)              r127.0<1>:f   r8.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (8|M0)               r208.0<1>:w   0x76543210:v                              
(W)     add (8|M0)               r218.0<1>:f   r127.0<1;1,0>:f   r128.0<1;1,0>:f  {Compacted,F@1}
(W)     add (8|M0)               r208.8<1>:w   r208.0<1;1,0>:w   8:w               {I@1}
(W)     mov (4|M0)               r186.0<1>:ud  r218.4<1;1,0>:ud                 {F@1}
        cmp (16|M0)   (eq)f1.0   null<1>:w     r208.0<1;1,0>:w   0:w               {I@2}
(W)     add (4|M0)               r219.0<1>:f   r218.0<1;1,0>:f   r186.0<1;1,0>:f  {I@2}
(W)     add (1|M0)               r220.0<1>:f   r219.0<0;1,0>:f   r219.2<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r220.1<1>:f   r219.1<0;1,0>:f   r219.3<0;1,0>:f 
(W)     add (1|M0)               r74.0<1>:f    r220.0<0;1,0>:f   r220.1<0;1,0>:f  {Compacted,F@1}
(~f1.0) goto (16|M0)                         L4464                  L4464                
L4432:
(W)     shl (1|M0)               r192.0<1>:d   r168.8<0;1,0>:ub  2:w              
(W)     send.slm (1|M0)          null     r192    r74:1   0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L4464:
        join (16|M0)                         L4480                                
L4480:
(W)     send.slm (1|M0)          r234     r168    null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r217.2<1>:ud  0x0:ud                             
(W)     mov (2|M0)               r217.10<1>:ub  r168.11<0;1,0>:ub              
(W)     mov (8|M0)               null<1>:ud    r234.0<1;1,0>:ud                 {$7.dst}
(W)     send.gtwy (1|M0)         null     r217    null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r191.0<1>:ud  0x0:uw                             
(W)     mov (1|M0)               r235.0<1>:f   r4.6<0;1,0>:ud                   {Compacted}
(W)     mov (1|M0)               r248.0<1>:ud  0x4F800000:ud                             
(W)     send.slm (1|M0)          r108     r191    null:0  0x0            0x0210C500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x8t.a32
(W)     and (1|M0)    (eq)f1.0   r245.0<1>:d   r235.0<0;1,0>:d   2139095040:d               {F@1}
(W)     and (1|M0)    (eq)f0.1   null<1>:d     r235.0<0;1,0>:d   8388607:d              
(W)     cmp (1|M0)    (ge)f1.1   null<1>:ud    r245.0<0;1,0>:ud  0x64000000:ud              {I@2}
(W&f1.0) sel (1|M0)              r251.0<1>:f   r248.0<0;1,0>:f   1.0:f              
(W&~f0.1) cmp (1|M0)  (eq)f0.1   null<1>:d     r245.0<0;1,0>:d   0:w              
(W)     add (1|M0)               r73.3<1>:f    r108.0<0;1,0>:f   0.0:f               {Compacted,$9.dst}
(W&~f1.1) sel (1|M0)             r244.0<1>:f   r251.0<0;1,0>:f   0x2F800000:f               {F@2}
(W)     add (1|M0)               r235.1<1>:f   r73.3<0;1,0>:f    r108.1<0;1,0>:f  {F@2}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted,F@2}
(W)     mul (1|M0)               r250.0<1>:f   r235.0<0;1,0>:f   r244.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r245.1<1>:f   r235.1<0;1,0>:f   r108.2<0;1,0>:f  {F@2}
(W)     math.inv (1|M0)          r249.0<1>:f   r250.0<0;1,0>:f                  {@2,$10}
(W)     add (1|M0)               r255.0<1>:f   r245.1<0;1,0>:f   r108.3<0;1,0>:f  {F@1}
(W)     add (1|M0)               r254.0<1>:f   r255.0<0;1,0>:f   r108.4<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r253.0<1>:f   r254.0<0;1,0>:f   r108.5<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r252.0<1>:f   r253.0<0;1,0>:f   r108.6<0;1,0>:f  {Compacted,F@1}
(W)     add (1|M0)               r242.0<1>:f   r252.0<0;1,0>:f   r108.7<0;1,0>:f  {Compacted,F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mul (1|M0)               r169.1<1>:f   r249.0<0;1,0>:f   r242.0<0;1,0>:f  {Compacted,F@1}
(W&f1.1) cmp (1|M0)   (eq)f1.1   null<1>:f     r242.0<0;1,0>:f   r235.0<0;1,0>:f  {I@1}
(W)     mul (1|M0)               r190.0<1>:f   r169.1<0;1,0>:f   r244.0<0;1,0>:f  {Compacted,F@2}
(W&~f1.1) sel (1|M0)             r189.0<1>:f   r190.0<0;1,0>:f   1.0:f               {F@1}
(W)     add (1|M0)               r188.0<1>:f   r189.0<0;1,0>:f   r4.7<0;1,0>:f    {Compacted,F@1}
(W)     math.rsqt (1|M0)         r4.2<1>:f     r188.0<0;1,0>:f                  {@1,$11}
(f0.0)  goto (16|M0)                         L4968                  L4968                
L4944:
        mov (16|M0)              r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted,$1.dst}
        goto (16|M0)                         L4968                  L12632                
L4968:
        join (16|M0)                         L12632                                
L4984:
        mov (16|M0)              r2.0<1>:f     r6.0<1;1,0>:f                    {Compacted,$1.dst}
L4992:
        sync.nop                             null                             {Compacted,$12.src}
        add (16|M0)              r70.0<1>:d    r73.1<0;1,0>:d    r2.0<1;1,0>:d    {Compacted,F@1}
        add3 (16|M0)             r66.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       128:w              
        add3 (16|M0)             r64.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       256:w              
        shl (16|M0)              r84.0<1>:d    r70.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (16|M0)              r80.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (16|M0)              r76.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$11.dst}
        addc (8|M0)              r36.0<1>:ud   r84.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        add3 (16|M0)             r62.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       384:w              
        add3 (16|M0)             r60.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       512:w               {$14.src}
        mov (8|M0)               r196.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r85.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        sync.nop                             null                             {Compacted,$6.src}
        shl (16|M0)              r74.0<1>:d    r62.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r68.0<1>:d    r60.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r213.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r150.0<1>:ud  r169.0<0;1,0>:ud  r84.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (16|M0)             r58.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       640:w              
        add3 (16|M0)             r56.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       768:w              
        mov (8|M0)               r228.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r151.0<1>:ud  r169.0<0;1,0>:ud  r85.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r154.0<1>:d   r58.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r110.0<1>:d   r56.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r180.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r34.0<1>:ud   r80.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r54.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       896:w              
        add3 (16|M0)             r52.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1024:w              
        mov (8|M0)               r198.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r35.0<1>:ud   r81.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r106.0<1>:d   r54.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r102.0<1>:d   r52.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r211.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r144.0<1>:ud  r169.0<0;1,0>:ud  r80.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (16|M0)             r50.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1152:w              
        add3 (16|M0)             r48.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1280:w              
        mov (8|M0)               r230.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r145.0<1>:ud  r169.0<0;1,0>:ud  r81.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r98.0<1>:d    r50.0<1;1,0>:d    2:w               {Compacted,I@4}
        sync.nop                             null                             {Compacted,$15.src}
        shl (16|M0)              r94.0<1>:d    r48.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r179.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted,$2.src}
        addc (8|M0)              r32.0<1>:ud   r76.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r46.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1408:w              
        add3 (16|M0)             r44.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1536:w              
        mov (8|M0)               r200.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r33.0<1>:ud   r77.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r90.0<1>:d    r46.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r86.0<1>:d    r44.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r209.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r140.0<1>:ud  r169.0<0;1,0>:ud  r76.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (16|M0)             r42.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1664:w              
        add3 (16|M0)             r40.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1792:w              
        mov (8|M0)               r232.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r141.0<1>:ud  r169.0<0;1,0>:ud  r77.0<1;1,0>:ud  {AccWrEn}
        shl (16|M0)              r82.0<1>:d    r42.0<1;1,0>:d    2:w               {Compacted,I@4}
        shl (16|M0)              r78.0<1>:d    r40.0<1;1,0>:d    2:w               {Compacted,I@4}
        mov (8|M8)               r178.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r30.0<1>:ud   r74.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (16|M0)             r38.0<1>:d    r73.1<0;0>:d      r2.0<1;0>:d       1920:w              
        shr (16|M0)              r120.0<1>:ud  r66.0<1;1,0>:ud   30:w              
        mov (8|M0)               r202.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r31.0<1>:ud   r75.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r124.0<1>:d   r38.0<1;1,0>:d    2:w               {Compacted,I@4}
        shr (16|M0)              r118.0<1>:ud  r64.0<1;1,0>:ud   30:w              
        mov (8|M8)               r207.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r136.0<1>:ud  r169.0<0;1,0>:ud  r74.0<1;1,0>:ud  {AccWrEn,Compacted}
        shr (16|M0)              r116.0<1>:ud  r62.0<1;1,0>:ud   30:w              
        shr (16|M0)              r114.0<1>:ud  r60.0<1;1,0>:ud   30:w              
        mov (8|M0)               r234.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r137.0<1>:ud  r169.0<0;1,0>:ud  r75.0<1;1,0>:ud  {AccWrEn}
        shr (16|M0)              r112.0<1>:ud  r58.0<1;1,0>:ud   30:w              
        shr (16|M0)              r122.0<1>:ud  r70.0<1;1,0>:ud   30:w              
        mov (8|M8)               r177.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r68.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        shr (16|M0)              r96.0<1>:ud   r50.0<1;1,0>:ud   30:w              
        shr (16|M0)              r92.0<1>:ud   r48.0<1;1,0>:ud   30:w              
        mov (8|M0)               r204.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r69.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r88.0<1>:ud   r46.0<1;1,0>:ud   30:w              
        shr (16|M0)              r104.0<1>:ud  r54.0<1;1,0>:ud   30:w              
        mov (8|M8)               r205.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r130.0<1>:ud  r169.0<0;1,0>:ud  r68.0<1;1,0>:ud  {AccWrEn,Compacted}
        shr (16|M0)              r100.0<1>:ud  r52.0<1;1,0>:ud   30:w              
        shr (16|M0)              r108.0<1>:ud  r56.0<1;1,0>:ud   30:w              
        mov (8|M0)               r244.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r131.0<1>:ud  r169.0<0;1,0>:ud  r69.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r65.1<2>:ud   r198.0<1;0>:ud    r120.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M8)              r63.1<2>:ud   r209.0<1;0>:ud    r119.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M0)              r61.1<2>:ud   r200.0<1;0>:ud    r118.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M8)              r59.1<2>:ud   r207.0<1;0>:ud    r117.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M8)               r176.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r154.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r53.1<2>:ud   r204.0<1;0>:ud    r114.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M0)              r57.1<2>:ud   r202.0<1;0>:ud    r116.0<1;0>:ud    r4.1<0>:ud      
        add3 (8|M8)              r55.1<2>:ud   r205.0<1;0>:ud    r115.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M0)               r65.0<2>:d    r34.0<1;1,0>:d                  
        mov (8|M0)               r206.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r155.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r63.0<2>:d    r33.0<1;1,0>:d                  
        mov (8|M0)               r61.0<2>:d    r32.0<1;1,0>:d                  
        mov (8|M8)               r59.0<2>:d    r31.0<1;1,0>:d                  
        mov (8|M0)               r53.0<2>:d    r28.0<1;1,0>:d                  
        mov (8|M8)               r203.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r126.0<1>:ud  r169.0<0;1,0>:ud  r154.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r57.0<2>:d    r30.0<1;1,0>:d                  
        mov (8|M8)               r55.0<2>:d    r29.0<1;1,0>:d                  
        add3 (8|M0)              r49.1<2>:ud   r206.0<1;0>:ud    r112.0<1;0>:ud    r4.1<0>:ud       {I@7}
        add3 (8|M8)              r51.1<2>:ud   r203.0<1;0>:ud    r113.0<1;0>:ud    r4.1<0>:ud       {I@5}
        mov (8|M0)               r246.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r127.0<1>:ud  r169.0<0;1,0>:ud  r155.0<1;1,0>:ud {AccWrEn}
        mov (8|M8)               r51.0<2>:d    r27.0<1;1,0>:d                  
        mov (8|M0)               r49.0<2>:d    r26.0<1;1,0>:d                  
        add3 (8|M0)              r242.0<1>:ud  r228.0<1;0>:ud    r73.2<0;0>:ud     r122.0<1>:ud    
        add3 (8|M8)              r219.0<1>:ud  r180.0<1;0>:ud    r73.2<0;0>:ud     r123.0<1>:ud    
        mov (8|M8)               r175.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r110.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r240.0<1>:ud  r230.0<1;0>:ud    r73.2<0;0>:ud     r120.0<1>:ud    
        add3 (8|M8)              r217.0<1>:ud  r179.0<1;0>:ud    r73.2<0;0>:ud     r121.0<1>:ud     {$8.src}
        add3 (8|M0)              r238.0<1>:ud  r232.0<1;0>:ud    r73.2<0;0>:ud     r118.0<1>:ud    
        add3 (8|M8)              r215.0<1>:ud  r178.0<1;0>:ud    r73.2<0;0>:ud     r119.0<1>:ud    
        mov (8|M0)               r208.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r25.0<1>:ud   r111.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r236.0<1>:ud  r234.0<1;0>:ud    r73.2<0;0>:ud     r116.0<1>:ud    
        add3 (8|M0)              r234.0<1>:ud  r244.0<1;0>:ud    r73.2<0;0>:ud     r114.0<1>:ud    
        add3 (8|M0)              r232.0<1>:ud  r246.0<1;0>:ud    r73.2<0;0>:ud     r112.0<1>:ud    
        mov (8|M8)               r201.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r128.0<1>:ud  r169.0<0;1,0>:ud  r110.0<1;1,0>:ud {AccWrEn,Compacted}
        add3 (8|M8)              r47.1<2>:ud   r201.0<1;0>:ud    r109.0<1;0>:ud    r4.1<0>:ud       {I@2}
        mov (8|M0)               r248.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r129.0<1>:ud  r169.0<0;1,0>:ud  r111.0<1;1,0>:ud {AccWrEn}
        mov (8|M8)               r47.0<2>:d    r25.0<1;1,0>:d                  
        add3 (8|M0)              r228.0<1>:ud  r248.0<1;0>:ud    r73.2<0;0>:ud     r108.0<1>:ud     {I@3}
        mov (8|M8)               r174.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r106.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r209.0<1>:ud  r174.0<1;0>:ud    r73.2<0;0>:ud     r109.0<1>:ud     {I@2}
        mov (8|M0)               r210.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r107.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r199.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r132.0<1>:ud  r169.0<0;1,0>:ud  r106.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r250.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r133.0<1>:ud  r169.0<0;1,0>:ud  r107.0<1;1,0>:ud {AccWrEn}
        mov (8|M8)               r183.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r102.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r212.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r103.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r197.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r134.0<1>:ud  r169.0<0;1,0>:ud  r102.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r252.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r135.0<1>:ud  r169.0<0;1,0>:ud  r103.0<1;1,0>:ud {AccWrEn}
        mov (8|M8)               r184.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r98.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,$13.src}
        add3 (8|M8)              r206.0<1>:ud  r184.0<1;0>:ud    r73.2<0;0>:ud     r101.0<1>:ud     {I@2}
        mov (8|M0)               r214.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r99.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r33.1<2>:ud   r214.0<1;0>:ud    r96.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r195.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r138.0<1>:ud  r169.0<0;1,0>:ud  r98.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r33.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               r254.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r139.0<1>:ud  r169.0<0;1,0>:ud  r99.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r214.0<1>:ud  r254.0<1;0>:ud    r73.2<0;0>:ud     r96.0<1>:ud      {I@2}
        mov (8|M8)               r186.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r94.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r204.0<1>:ud  r186.0<1;0>:ud    r73.2<0;0>:ud     r97.0<1>:ud      {I@2}
        mov (8|M0)               r216.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r95.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r29.1<2>:ud   r216.0<1;0>:ud    r92.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r191.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r142.0<1>:ud  r169.0<0;1,0>:ud  r94.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r29.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M8)              r31.1<2>:ud   r191.0<1;0>:ud    r93.0<1;0>:ud     r4.1<0>:ud       {I@3}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        addc (8|M8)              r143.0<1>:ud  r169.0<0;1,0>:ud  r95.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r31.0<2>:d    r17.0<1;1,0>:d                  
        send.dc0 (8|M0)          null     r168    r6:1    0x0            0x020F0008           {A@3,$4} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r187.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r14.0<1>:ud   r90.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r200.0<1>:ud  r187.0<1;0>:ud    r73.2<0;0>:ud     r93.0<1>:ud      {I@2}
        mov (8|M0)               r218.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r91.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r186     r61     null:0  0x0            0x08200580           {A@3,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r61.1<2>:ud   r240.0<1;1,0>:ud                 {$5.src}
        add3 (8|M0)              r25.1<2>:ud   r218.0<1;0>:ud    r88.0<1;0>:ud     r4.1<0>:ud       {I@3}
        mov (8|M8)               r188.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r146.0<1>:ud  r169.0<0;1,0>:ud  r90.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r25.0<2>:d    r14.0<1;1,0>:d                  
        mov (8|M8)               r63.1<2>:ud   r217.0<1;1,0>:ud                
        mov (8|M0)               r61.0<2>:d    r144.0<1;1,0>:d                 
        add3 (8|M8)              r27.1<2>:ud   r188.0<1;0>:ud    r89.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M8)              r147.0<1>:ud  r169.0<0;1,0>:ud  r91.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r27.0<2>:d    r15.0<1;1,0>:d                  
        mov (8|M8)               r63.0<2>:d    r145.0<1;1,0>:d                 
        send.dc0 (8|M0)          null     r168    r6:1    0x0            0x020F0009           {A@4,$7} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r189.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r86.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,$3.src}
        add3 (8|M8)              r201.0<1>:ud  r189.0<1;0>:ud    r73.2<0;0>:ud     r89.0<1>:ud      {I@2}
        mov (8|M0)               r220.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r87.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r185.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r148.0<1>:ud  r169.0<0;1,0>:ud  r86.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        addc (8|M8)              r149.0<1>:ud  r169.0<0;1,0>:ud  r87.0<1;1,0>:ud  {AccWrEn}
        send.dc0 (8|M0)          null     r168    r6:1    0x0            0x020F000A           {A@2,$9} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r190.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r10.0<1>:ud   r82.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r222.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r83.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r182.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r152.0<1>:ud  r169.0<0;1,0>:ud  r82.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        addc (8|M8)              r153.0<1>:ud  r169.0<0;1,0>:ud  r83.0<1;1,0>:ud  {AccWrEn}
        send.dc0 (8|M0)          null     r168    r6:1    0x0            0x020F0000           {A@2,$10} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r192.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r78.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r224.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r79.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r181.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r156.0<1>:ud  r169.0<0;1,0>:ud  r78.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M8)              r157.0<1>:ud  r169.0<0;1,0>:ud  r79.0<1;1,0>:ud  {AccWrEn}
        send.dc0 (8|M0)          null     r168    r6:1    0x0            0x020F0001           {A@2,$1} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r193.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r6.0<1>:ud    r124.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn,Compacted,$1.src}
        mov (8|M0)               r226.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r7.0<1>:ud    r125.0<1;1,0>:ud  r4.0<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r158.0<1>:ud  r169.0<0;1,0>:ud  r124.0<1;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r159.0<1>:ud  r169.0<0;1,0>:ud  r125.0<1;1,0>:ud {AccWrEn}
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0002           {A@2,$4} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r194.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r162.0<1>:ud  r84.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
(W)     send.dc0 (16|M0)         r174     r168    null:0  0x0            0x021C000A           {$6} // wr:1h+0, rd:1; hword scratch block read x1
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M8)              r163.0<1>:ud  r85.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r84.0<1>:ud   r44.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r45.1<2>:ud   r208.0<1;0>:ud    r108.0<1;0>:ud    r4.1<0>:ud      
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0003           {A@4,$8} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r223.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r164.0<1>:ud  r80.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r45.0<2>:d    r24.0<1;1,0>:d                  
        add3 (8|M8)              r202.0<1>:ud  r190.0<1;0>:ud    r73.2<0;0>:ud     r85.0<1>:ud      {I@5}
        add3 (8|M8)              r208.0<1>:ud  r183.0<1;0>:ud    r73.2<0;0>:ud     r105.0<1>:ud    
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        addc (8|M8)              r165.0<1>:ud  r81.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r80.0<1>:ud   r42.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r43.1<2>:ud   r199.0<1;0>:ud    r105.0<1;0>:ud    r4.1<0>:ud      
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0004           {A@4,$7} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r225.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r166.0<1>:ud  r76.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r17.1<2>:ud   r222.0<1;0>:ud    r80.0<1;0>:ud     r4.1<0>:ud       {I@4}
        mov (8|M0)               r17.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r43.0<2>:d    r23.0<1;1,0>:d                  
        add3 (8|M8)              r23.1<2>:ud   r185.0<1;0>:ud    r85.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$7.src}
        addc (8|M8)              r167.0<1>:ud  r77.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r76.0<1>:ud   r40.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r41.1<2>:ud   r210.0<1;0>:ud    r104.0<1;0>:ud    r4.1<0>:ud      
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0005           {A@4,$9} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r227.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r170.0<1>:ud  r74.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r41.0<2>:d    r22.0<1;1,0>:d                  
        add3 (8|M8)              r15.1<2>:ud   r181.0<1;0>:ud    r77.0<1;0>:ud     r4.1<0>:ud       {I@5}
        mov (8|M8)               r15.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M8)               r23.0<2>:d    r13.0<1;1,0>:d                  
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$9.src}
        addc (8|M8)              r171.0<1>:ud  r75.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r74.0<1>:ud   r38.0<1;1,0>:ud   30:w              
        add3 (8|M8)              r39.1<2>:ud   r197.0<1;0>:ud    r101.0<1;0>:ud    r4.1<0>:ud      
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0006           {A@4,$10} // wr:1h+1, rd:0; hword scratch block write x1
        mov (8|M8)               r229.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r172.0<1>:ud  r68.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r67.1<2>:ud   r211.0<1;0>:ud    r121.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M8)               r67.0<2>:d    r35.0<1;1,0>:d                  
        mov (8|M8)               r39.0<2>:d    r21.0<1;1,0>:d                  
        add3 (8|M0)              r21.1<2>:ud   r220.0<1;0>:ud    r84.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M8)              r173.0<1>:ud  r69.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r69.1<2>:ud   r196.0<1;0>:ud    r122.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M0)               r69.0<2>:d    r36.0<1;1,0>:d                  
        add3 (8|M8)              r35.1<2>:ud   r195.0<1;0>:ud    r97.0<1;0>:ud     r4.1<0>:ud      
        send.dc0 (8|M0)          null     r168    r72:1   0x0            0x020F0007           {A@5,$4} // wr:1h+1, rd:0; hword scratch block write x1
        add3 (8|M8)              r71.1<2>:ud   r213.0<1;0>:ud    r123.0<1;0>:ud    r4.1<0>:ud       {$4.src}
        mov (8|M8)               r71.0<2>:d    r37.0<1;1,0>:d                  
        add3 (8|M0)              r37.1<2>:ud   r212.0<1;0>:ud    r100.0<1;0>:ud    r4.1<0>:ud      
        mov (8|M8)               r35.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r37.0<2>:d    r20.0<1;1,0>:d                  
        add3 (8|M8)              r19.1<2>:ud   r182.0<1;0>:ud    r81.0<1;0>:ud     r4.1<0>:ud      
        add3 (8|M0)              r9.1<2>:ud    r226.0<1;0>:ud    r74.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M0)               r21.0<2>:d    r12.0<1;1,0>:d                  
        mov (8|M8)               r19.0<2>:d    r11.0<1;1,0>:d                  
        mov (8|M0)               r9.0<2>:d     r6.0<1;1,0>:d                   
        add3 (8|M8)              r11.1<2>:ud   r5.0<1;0>:ud      r75.0<1;0>:ud     r4.1<0>:ud      
(W)     send.dc0 (16|M0)         r5       r168    null:0  0x0            0x022C1008           {A@1,$11} // wr:1h+0, rd:2; hword scratch block read x2
        add3 (8|M0)              r13.1<2>:ud   r224.0<1;0>:ud    r76.0<1;0>:ud     r4.1<0>:ud      
        mov (8|M8)               r11.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r13.0<2>:d    r8.0<1;1,0>:d                   
        send.ugm (16|M0)         r188     r65     null:0  0x0            0x08200580           {$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r65.1<2>:ud   r242.0<1;1,0>:ud                 {$7.src}
        mov (8|M8)               r67.1<2>:ud   r219.0<1;1,0>:ud                
        send.ugm (16|M0)         r190     r69     null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r65.0<2>:d    r150.0<1;1,0>:d                 
        mov (8|M8)               r67.0<2>:d    r151.0<1;1,0>:d                 
        add3 (8|M8)              r211.0<1>:ud  r176.0<1;0>:ud    r73.2<0;0>:ud     r115.0<1>:ud    
        add3 (8|M8)              r213.0<1>:ud  r177.0<1;0>:ud    r73.2<0;0>:ud     r117.0<1>:ud    
        send.ugm (16|M0)         r176     r41     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r41.1<2>:ud   r228.0<1;1,0>:ud                 {$0.src}
        mov (8|M8)               r43.1<2>:ud   r209.0<1;1,0>:ud                
        send.ugm (16|M0)         r69      r25     null:0  0x0            0x08200580           {$9} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r41.0<2>:d    r128.0<1;1,0>:d                 
        mov (8|M8)               r43.0<2>:d    r129.0<1;1,0>:d                 
        send.ugm (16|M0)         r128     r65     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r221.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r160.0<1>:ud  r154.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r210.0<1>:ud  r175.0<1;0>:ud    r73.2<0;0>:ud     r113.0<1>:ud    
        send.ugm (16|M0)         r184     r57     null:0  0x0            0x08200580           {$13} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r182     r53     null:0  0x0            0x08200580           {$15} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r244.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r57.1<2>:ud   r238.0<1;1,0>:ud                 {$13.src}
        mov (8|M8)               r59.1<2>:ud   r215.0<1;1,0>:ud                
        addc (8|M8)              r161.0<1>:ud  r155.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r180     r49     null:0  0x0            0x08200580           {$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r53.1<2>:ud   r236.0<1;1,0>:ud                 {$15.src}
        mov (8|M8)               r55.1<2>:ud   r213.0<1;1,0>:ud                
        mov (8|M0)               r57.0<2>:d    r140.0<1;1,0>:d                 
        mov (8|M8)               r59.0<2>:d    r141.0<1;1,0>:d                 
        send.ugm (16|M0)         r178     r45     null:0  0x0            0x08200580           {$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r49.1<2>:ud   r234.0<1;1,0>:ud                 {$10.src}
        mov (8|M8)               r51.1<2>:ud   r211.0<1;1,0>:ud                
        mov (8|M0)               r53.0<2>:d    r136.0<1;1,0>:d                 
        mov (8|M8)               r55.0<2>:d    r137.0<1;1,0>:d                 
        mov (8|M0)               r45.1<2>:ud   r232.0<1;1,0>:ud                 {$14.src}
        mov (8|M8)               r47.1<2>:ud   r210.0<1;1,0>:ud                
        mov (8|M0)               r49.0<2>:d    r130.0<1;1,0>:d                 
        mov (8|M8)               r51.0<2>:d    r131.0<1;1,0>:d                 
        mov (8|M0)               r45.0<2>:d    r126.0<1;1,0>:d                 
        mov (8|M8)               r47.0<2>:d    r127.0<1;1,0>:d                 
        send.ugm (16|M0)         r65      r61     null:0  0x0            0x08200580           {$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r136.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r61      r57     null:0  0x0            0x08200580           {$12} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r203.0<1>:ud  r192.0<1;0>:ud    r73.2<0;0>:ud     r81.0<1>:ud     
        addc (8|M0)              r126.0<1>:ud  r110.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         r57      r53     null:0  0x0            0x08200580           {A@7,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r53      r49     null:0  0x0            0x08200580           {A@6,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r49      r45     null:0  0x0            0x08200580           {A@4,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r205.0<1>:ud  r194.0<1;0>:ud    r73.2<0;0>:ud     r75.0<1>:ud     
        send.ugm (16|M0)         r45      r41     null:0  0x0            0x08200580           {$8} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r194     r13     null:0  0x0            0x08200580           {A@1,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r44.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$8.src}
        add3 (8|M0)              r224.0<1>:ud  r5.0<1;0>:ud      r73.2<0;0>:ud     r92.0<1>:ud      {$11.dst}
        add3 (8|M0)              r218.0<1>:ud  r6.0<1;0>:ud      r73.2<0;0>:ud     r88.0<1>:ud     
(W)     send.dc0 (16|M0)         r5       r168    null:0  0x0            0x024C2000           {A@1,$7} // wr:1h+0, rd:4; hword scratch block read x4
        mov (8|M8)               r15.1<2>:ud   r203.0<1;1,0>:ud                 {$11.src}
        addc (8|M8)              r127.0<1>:ud  r111.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r15.0<2>:d    r153.0<1;1,0>:d                 
        send.ugm (16|M0)         r198     r21     null:0  0x0            0x08200580           {$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r23.1<2>:ud   r201.0<1;1,0>:ud                 {$2.src}
        mov (8|M8)               r201.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r212.0<1>:ud  r174.0<1;0>:ud    r73.2<0;0>:ud     r84.0<1>:ud      {$6.dst}
        send.ugm (16|M0)         r196     r17     null:0  0x0            0x08200580           {$0} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r19.1<2>:ud   r202.0<1;1,0>:ud                 {$0.src}
        mov (8|M8)               r19.0<2>:d    r149.0<1;1,0>:d                 
        mov (8|M0)               r17.1<2>:ud   r212.0<1;1,0>:ud                 {I@3}
        mov (8|M0)               r17.0<2>:d    r148.0<1;1,0>:d                 
        add3 (8|M0)              r226.0<1>:ud  r250.0<1;0>:ud    r73.2<0;0>:ud     r104.0<1>:ud    
        send.ugm (16|M0)         r71      r29     null:0  0x0            0x08200580           {$9} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M0)              r220.0<1>:ud  r252.0<1;0>:ud    r73.2<0;0>:ud     r100.0<1>:ud    
        send.ugm (16|M0)         r47      r17     null:0  0x0            0x08200580           {A@3,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r31.1<2>:ud   r204.0<1;1,0>:ud                 {$9.src}
        send.ugm (16|M0)         r174     r37     null:0  0x0            0x08200580           {$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r21.1<2>:ud   r218.0<1;1,0>:ud                
        mov (8|M8)               r23.0<2>:d    r147.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r37.1<2>:ud   r226.0<1;1,0>:ud                 {I@5}
        mov (8|M8)               r39.1<2>:ud   r208.0<1;1,0>:ud                
        mov (8|M0)               r21.0<2>:d    r146.0<1;1,0>:d                 
        mov (8|M0)               r37.0<2>:d    r132.0<1;1,0>:d                 
        mov (8|M8)               r39.0<2>:d    r133.0<1;1,0>:d                 
        send.ugm (16|M0)         r154     r33     null:0  0x0            0x08200580           {$15} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$15.src}
        mov (8|M0)               r33.1<2>:ud   r220.0<1;1,0>:ud                 {I@7}
        mov (8|M8)               r35.1<2>:ud   r206.0<1;1,0>:ud                
        mov (8|M0)               r33.0<2>:d    r134.0<1;1,0>:d                 
        mov (8|M8)               r35.0<2>:d    r135.0<1;1,0>:d                 
        send.ugm (16|M0)         r134     r21     null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M8)               r27.1<2>:ud   r200.0<1;1,0>:ud                 {$9.src}
        mov (8|M0)               r25.1<2>:ud   r224.0<1;1,0>:ud                
        mov (8|M8)               r27.0<2>:d    r143.0<1;1,0>:d                 
        mov (8|M0)               r25.0<2>:d    r142.0<1;1,0>:d                 
        mov (8|M0)               r29.1<2>:ud   r214.0<1;1,0>:ud                
        mov (8|M8)               r31.0<2>:d    r139.0<1;1,0>:d                 
        mov (8|M0)               r29.0<2>:d    r138.0<1;1,0>:d                 
        send.ugm (16|M0)         r42      r37     null:0  0x0            0x08200580           {$14} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r130     r25     null:0  0x0            0x08200580           {A@4,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$4.src}
        mul (16|M0)              r26.0<1>:f    r176.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$0.dst}
(W)     send.dc0 (16|M0)         r177     r168    null:0  0x0            0x021C0007           {A@1,$12} // wr:1h+0, rd:1; hword scratch block read x1
        send.ugm (16|M0)         r59      r29     null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        send.ugm (16|M0)         r51      r33     null:0  0x0            0x08200580           {$1} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r207.0<1>:ud  r193.0<1;0>:ud    r73.2<0;0>:ud     r77.0<1>:ud     
        send.ugm (16|M0)         r192     r9      null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mul (16|M0)              acc2.0<1>:f   r188.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$7.dst}
        mov (8|M8)               r11.1<2>:ud   r207.0<1;1,0>:ud                 {$6.src}
        mov (8|M8)               r11.0<2>:d    r157.0<1;1,0>:d                 
        mul (16|M0)              acc4.0<1>:f   r186.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$5.dst}
        mul (16|M0)              acc6.0<1>:f   r184.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$13.dst}
        sync.allrd                           ($1,$5)                
        mul (16|M0)              r32.0<1>:f    r182.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$15.dst}
        mul (16|M0)              r30.0<1>:f    r180.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$10.dst}
        add3 (8|M0)              r222.0<1>:ud  r5.0<1;0>:ud      r73.2<0;0>:ud     r80.0<1>:ud      {$7.dst}
        add3 (8|M0)              r216.0<1>:ud  r7.0<1;0>:ud      r73.2<0;0>:ud     r74.0<1>:ud     
        add3 (8|M0)              r230.0<1>:ud  r6.0<1;0>:ud      r73.2<0;0>:ud     r76.0<1>:ud     
        mov (8|M8)               r7.1<2>:ud    r205.0<1;1,0>:ud                
        mov (8|M8)               r7.0<2>:d     r159.0<1;1,0>:d                 
        mov (8|M0)               r13.1<2>:ud   r222.0<1;1,0>:ud                 {I@5}
        mov (8|M0)               r13.0<2>:d    r152.0<1;1,0>:d                 
        mov (8|M0)               r5.1<2>:ud    r216.0<1;1,0>:ud                 {I@6}
        mov (8|M0)               r5.0<2>:d     r158.0<1;1,0>:d                 
        mov (8|M0)               r9.1<2>:ud    r230.0<1;1,0>:ud                 {I@7}
        mov (8|M0)               r9.0<2>:d     r156.0<1;1,0>:d                 
        send.ugm (16|M0)         r55      r13     null:0  0x0            0x08200580           {A@5,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r14.0<1>:ud   r106.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,Compacted,$7.src}
        send.ugm (16|M0)         r132     r5      null:0  0x0            0x08200580           {A@4,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$8.src}
        mul (16|M0)              r6.0<1>:f     r190.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$2.dst}
        mov (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r107.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         r63      r9      null:0  0x0            0x08200580           {A@4,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r11.1<2>:ud   r223.0<1;0>:ud    r123.0<1;0>:ud    r4.5<0>:ud       {$11.src}
        mov (8|M8)               r11.0<2>:d    r163.0<1;1,0>:d                 
        mov (8|M8)               r202.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r18.0<1>:ud   r102.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,Compacted,$3.src}
        sync.nop                             null                             {Compacted,$14.src}
        mul (16|M0)              r40.0<1>:f    acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mul (16|M0)              r36.0<1>:f    acc4.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mov (8|M0)               r106.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r103.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              r34.0<1>:f    acc6.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$1.dst}
        mul (16|M0)              r32.0<1>:f    r32.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,F@6}
        mov (8|M8)               r203.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r98.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (16|M0)              r30.0<1>:f    r30.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@6}
        mul (16|M0)              acc2.0<1>:f   r178.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$14.dst}
        mov (8|M0)               r102.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r99.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mul (16|M0)              acc4.0<1>:f   r71.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$9.dst}
        mul (16|M0)              r28.0<1>:f    acc2.0<1;1,0>:f   r45.0<1;1,0>:f   {Compacted,$8.dst}
        mov (8|M8)               r204.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r94.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mul (16|M0)              acc2.0<1>:f   r174.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$13.dst}
        add3 (8|M8)              r71.1<2>:ud   r203.0<1;0>:ud    r101.0<1;0>:ud    r4.5<0>:ud       {A@3}
        add3 (8|M0)              r57.1<2>:ud   r102.0<1;0>:ud    r96.0<1;0>:ud     r4.5<0>:ud       {I@5}
        mov (8|M0)               r98.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r95.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,$10.src}
        mul (16|M0)              acc6.0<1>:f   r69.0<1;1,0>:f    r4.2<0;1,0>:f    {Compacted,$9.dst}
        mul (16|M0)              r68.0<1>:f    r6.0<1;1,0>:f     r128.0<1;1,0>:f  {Compacted,$3.dst}
(W)     send.dc0 (16|M0)         r5       r168    null:0  0x0            0x024C2003           {A@1,$9} // wr:1h+0, rd:4; hword scratch block read x4
        mov (8|M8)               r207.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r180.0<1>:ud  r90.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        sync.nop                             null                             {Compacted,$10.dst}
        mul (16|M0)              r94.0<1>:f    acc6.0<1;1,0>:f   r134.0<1;1,0>:f  {Compacted,A@3}
        mul (16|M0)              acc6.0<1>:f   r154.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$15.dst}
        mov (8|M8)               r71.0<2>:d    r19.0<1;1,0>:d                  
        mov (8|M0)               r57.0<2>:d    r16.0<1;1,0>:d                  
        add (16|M0)              r232.0<1>:d   r2.0<1;1,0>:d     2048:w              
        mul (16|M0)              r26.0<1>:f    r26.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,$14.dst}
        mul (16|M0)              r38.0<1>:f    acc4.0<1;1,0>:f   r130.0<1;1,0>:f  {Compacted,$4.dst}
        mul (16|M0)              r22.0<1>:f    acc6.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,$5.dst}
        mul (16|M0)              r24.0<1>:f    acc2.0<1;1,0>:f   r51.0<1;1,0>:f   {Compacted}
        add3 (8|M8)              r59.1<2>:ud   r204.0<1;0>:ud    r97.0<1;0>:ud     r4.5<0>:ud       {F@2}
        mov (8|M8)               r59.0<2>:d    r17.0<1;1,0>:d                  
        mul (16|M0)              acc2.0<1>:f   r192.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted}
        mul (16|M0)              r178.0<1>:f   acc2.0<1;1,0>:f   r132.0<1;1,0>:f  {Compacted,$8.dst}
        add3 (8|M0)              r9.1<2>:ud    r5.0<1;0>:ud      r122.0<1;0>:ud    r4.5<0>:ud       {$9.dst}
        mov (8|M0)               r9.0<2>:d     r162.0<1;1,0>:d                 
        send.ugm (16|M0)         null     r9      r68:2   0x0            0x08000584           {A@1,$10} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r9.1<2>:ud    r6.0<1;0>:ud      r120.0<1;0>:ud    r4.5<0>:ud       {$10.src}
        add3 (8|M8)              r11.1<2>:ud   r225.0<1;0>:ud    r121.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M0)               r9.0<2>:d     r164.0<1;1,0>:d                 
        mov (8|M8)               r11.0<2>:d    r165.0<1;1,0>:d                 
        add3 (8|M0)              r5.1<2>:ud    r177.0<1;0>:ud    r114.0<1;0>:ud    r4.5<0>:ud       {$12.dst}
        mov (8|M0)               r5.0<2>:d     r172.0<1;1,0>:d                 
        add3 (8|M0)              r69.1<2>:ud   r106.0<1;0>:ud    r100.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M0)               r69.0<2>:d    r18.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r9      r40:2   0x0            0x08000584           {A@5,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r9.1<2>:ud    r7.0<1;0>:ud      r118.0<1;0>:ud    r4.5<0>:ud       {$4.src}
        add3 (8|M8)              r11.1<2>:ud   r227.0<1;0>:ud    r119.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M0)               r9.0<2>:d     r166.0<1;1,0>:d                 
        mov (8|M8)               r11.0<2>:d    r167.0<1;1,0>:d                 
        mul (16|M0)              acc2.0<1>:f   r198.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$2.dst}
        send.ugm (16|M0)         null     r9      r36:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r9.1<2>:ud    r8.0<1;0>:ud      r116.0<1;0>:ud    r4.5<0>:ud       {$5.src}
        add3 (8|M8)              r11.1<2>:ud   r229.0<1;0>:ud    r117.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M0)               r9.0<2>:d     r170.0<1;1,0>:d                 
        add3 (8|M8)              r7.1<2>:ud    r221.0<1;0>:ud    r115.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M8)               r11.0<2>:d    r171.0<1;1,0>:d                 
        mov (8|M8)               r7.0<2>:d     r173.0<1;1,0>:d                 
        add3 (8|M8)              r36.1<2>:ud   r207.0<1;0>:ud    r93.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M8)               r36.0<2>:d    r21.0<1;1,0>:d                  
        mul (16|M0)              acc4.0<1>:f   r196.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$0.dst}
        send.ugm (16|M0)         null     r9      r34:2   0x0            0x08000584           {A@4,$9} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r5      r32:2   0x0            0x08000584           {A@3,$1} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r244.0<1;0>:ud    r112.0<1;0>:ud    r4.5<0>:ud       {$1.src}
        mov (8|M0)               r5.0<2>:d     r160.0<1;1,0>:d                 
        mov (8|M0)               r160.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r181.0<1>:ud  r91.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        add3 (8|M8)              r7.1<2>:ud    r136.0<1;0>:ud    r113.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M8)               r7.0<2>:d     r161.0<1;1,0>:d                 
        add3 (8|M0)              r111.1<2>:ud  r110.0<1;0>:ud    r104.0<1;0>:ud    r4.5<0>:ud      
        add3 (8|M8)              r113.1<2>:ud  r202.0<1;0>:ud    r105.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M8)               r130.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r182.0<1>:ud  r86.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         null     r5      r30:2   0x0            0x08000584           {A@5,$6} // wr:4+2, rd:0; store.ugm.d32.a64
        add3 (8|M0)              r5.1<2>:ud    r44.0<1;0>:ud     r108.0<1;0>:ud    r4.5<0>:ud       {$6.src}
        add3 (8|M8)              r7.1<2>:ud    r201.0<1;0>:ud    r109.0<1;0>:ud    r4.5<0>:ud      
        mov (8|M0)               r166.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r183.0<1>:ud  r87.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r5.0<2>:d     r126.0<1;1,0>:d                 
        mov (8|M8)               r7.0<2>:d     r127.0<1;1,0>:d                 
        mov (8|M0)               r111.0<2>:d   r14.0<1;1,0>:d                  
        mov (8|M8)               r113.0<2>:d   r15.0<1;1,0>:d                  
        mov (8|M8)               r131.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r186.0<1>:ud  r82.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r34.1<2>:ud   r98.0<1;0>:ud     r92.0<1;0>:ud     r4.5<0>:ud       {$9.src}
        mov (8|M0)               r34.0<2>:d    r20.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r5      r28:2   0x0            0x08000584           {A@7,$10} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M0)               r174.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r187.0<1>:ud  r83.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         null     r111    r26:2   0x0            0x08000584           {A@7,$7} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@5}
        send.ugm (16|M0)         null     r69     r24:2   0x0            0x08000584           {$12} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (8|M8)               r134.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r190.0<1>:ud  r78.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        send.ugm (16|M0)         null     r57     r22:2   0x0            0x08000584           {$14} // wr:4+2, rd:0; store.ugm.d32.a64
        add (16|M0)              r110.0<1>:d   r2.0<1;1,0>:d     3968:w               {$7.src}
        mov (8|M0)               r176.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r191.0<1>:ud  r79.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        send.ugm (16|M0)         null     r34     r38:2   0x0            0x08000584           {A@7,$4} // wr:4+2, rd:0; store.ugm.d32.a64
        mul (16|M0)              acc6.0<1>:f   r194.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$11.dst}
        mov (8|M8)               r135.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r200.0<1>:ud  r124.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M8)              r40.1<2>:ud   r130.0<1;0>:ud    r89.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M0)              r38.1<2>:ud   r160.0<1;0>:ud    r88.0<1;0>:ud     r4.5<0>:ud       {$4.src}
        add3 (8|M0)              r16.1<2>:ud   r166.0<1;0>:ud    r84.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r18.1<2>:ud   r131.0<1;0>:ud    r85.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r184.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r201.0<1>:ud  r125.0<1;1,0>:ud  r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r40.0<2>:d    r181.0<1;1,0>:d                 
        mov (8|M0)               r38.0<2>:d    r180.0<1;1,0>:d                 
        mul (16|M0)              r164.0<1>:f   acc2.0<1;1,0>:f   r47.0<1;1,0>:f   {Compacted,$3.dst}
        mov (8|M8)               r129.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r9.1<2>:ud    r174.0<1;0>:ud    r80.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r11.1<2>:ud   r134.0<1;0>:ud    r81.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r16.0<2>:d    r182.0<1;1,0>:d                 
        mov (8|M8)               r18.0<2>:d    r183.0<1;1,0>:d                 
        mul (16|M0)              r170.0<1>:f   acc4.0<1;1,0>:f   r55.0<1;1,0>:f   {Compacted,$7.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r110.0<1;1,0>:ud  r4.6<0;1,0>:ud  
        add3 (8|M0)              r5.1<2>:ud    r176.0<1;0>:ud    r76.0<1;0>:ud     r4.5<0>:ud       {$10.src}
        add3 (8|M8)              r7.1<2>:ud    r135.0<1;0>:ud    r77.0<1;0>:ud     r4.5<0>:ud      
        mov (8|M0)               r9.0<2>:d     r186.0<1;1,0>:d                 
        mov (8|M8)               r11.0<2>:d    r187.0<1;1,0>:d                 
        mul (16|M0)              r172.0<1>:f   acc6.0<1;1,0>:f   r63.0<1;1,0>:f   {Compacted,$11.dst}
        add3 (8|M0)              r238.1<2>:ud  r184.0<1;0>:ud    r74.0<1;0>:ud     r4.5<0>:ud      
        add3 (8|M8)              r240.1<2>:ud  r129.0<1;0>:ud    r75.0<1;0>:ud     r4.5<0>:ud       {I@7}
        mov (8|M0)               r5.0<2>:d     r190.0<1;1,0>:d                 
        mov (8|M8)               r7.0<2>:d     r191.0<1;1,0>:d                 
        mov (8|M0)               r238.0<2>:d   r200.0<1;1,0>:d                 
        mov (8|M8)               r240.0<2>:d   r201.0<1;1,0>:d                 
        send.ugm (16|M0)         null     r38     r94:2   0x0            0x08000584           {$15} // wr:4+2, rd:0; store.ugm.d32.a64
        sync.nop                             null                             {Compacted,F@3}
        send.ugm (16|M0)         null     r16     r164:2  0x0            0x08000584           {$13} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r9      r170:2  0x0            0x08000584           {A@2,$3} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r5      r172:2  0x0            0x08000584           {A@1,$0} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r238    r178:2  0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
        mov (16|M0)              r2.0<1>:f     r232.0<1;1,0>:f                  {Compacted}
(~f0.1) goto (16|M0)                         L12632                  L12632                
L12608:
        mov (16|M0)              r2.0<1>:f     r232.0<1;1,0>:f                  {Compacted}
(W)     jmpi                                 L4992                                
L12632:
        join (16|M0)                         L12648                                
L12648:
        sync.nop                             null                             {Compacted,$11.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {F@1}
(~f0.1) goto (16|M0)                         L13176                  L13176                
L12688:
        add (16|M0)              r162.0<1>:d   r73.1<0;1,0>:d    r2.0<1;1,0>:d    {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     128:w               {Compacted,$1.dst}
        shl (16|M0)              r14.0<1>:d    r162.0<1;1,0>:d   2:w               {Compacted,I@2}
        shr (16|M0)              r22.0<1>:ud   r162.0<1;1,0>:ud  30:w               {$14.src}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r2.0<1;1,0>:ud    r4.6<0;1,0>:ud   {I@3}
        addc (8|M0)              r154.0<1>:ud  r14.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@3}
        mov (8|M0)               r124.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r155.0<1>:ud  r15.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r250.1<2>:ud  r124.0<1;0>:ud    r22.0<1;0>:ud     r4.1<0>:ud       {I@2}
        mov (8|M8)               r117.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r158.0<1>:ud  r169.0<0;1,0>:ud  r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r250.0<2>:d   r154.0<1;1,0>:d                 
        add3 (8|M8)              r252.1<2>:ud  r117.0<1;0>:ud    r23.0<1;0>:ud     r4.1<0>:ud       {I@3}
        mov (8|M0)               r122.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r159.0<1>:ud  r169.0<0;1,0>:ud  r15.0<1;1,0>:ud  {AccWrEn}
        mov (8|M8)               r252.0<2>:d   r155.0<1;1,0>:d                 
        add3 (8|M0)              r118.0<1>:ud  r122.0<1;0>:ud    r73.2<0;0>:ud     r22.0<1>:ud      {I@3}
        mov (8|M8)               r115.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r104     r250    null:0  0x0            0x08200580           {A@3,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        addc (8|M0)              r156.0<1>:ud  r14.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r242.1<2>:ud  r118.0<1;1,0>:ud                 {I@3}
        add3 (8|M8)              r116.0<1>:ud  r115.0<1;0>:ud    r73.2<0;0>:ud     r23.0<1>:ud      {I@3}
        mov (8|M0)               r242.0<2>:d   r158.0<1;1,0>:d                 
        mov (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r157.0<1>:ud  r15.0<1;1,0>:ud   r4.4<0;1,0>:ud   {AccWrEn}
        mov (8|M8)               r244.1<2>:ud  r116.0<1;1,0>:ud                 {I@4}
        mov (8|M8)               r244.0<2>:d   r159.0<1;1,0>:d                 
        sync.nop                             null                             {Compacted,$5.src}
        add3 (8|M0)              r234.1<2>:ud  r120.0<1;0>:ud    r22.0<1;0>:ud     r4.5<0>:ud       {I@4}
        mov (8|M8)               r114.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r234.0<2>:d   r156.0<1;1,0>:d                 
        send.ugm (16|M0)         r92      r242    null:0  0x0            0x08200580           {A@4,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r236.1<2>:ud  r114.0<1;0>:ud    r23.0<1;0>:ud     r4.5<0>:ud       {I@2}
        mov (8|M8)               r236.0<2>:d   r157.0<1;1,0>:d                 
        mul (16|M0)              acc0.0<1>:f   r104.0<1;1,0>:f   r4.2<0;1,0>:f    {Compacted,$9.dst}
        mul (16|M0)              r98.0<1>:f    acc0.0<1;1,0>:f   r92.0<1;1,0>:f   {Compacted,$10.dst}
        send.ugm (16|M0)         null     r234    r98:2   0x0            0x08000584           {A@1,$5} // wr:4+2, rd:0; store.ugm.d32.a64
(f0.0)  goto.b (16|M0)                       L13176                  L12688                
L13176:
        join (16|M0)                         L13192                                
L13192:
(W)     mov (8|M0)               r240.0<1>:f   r168.0<1;1,0>:f                  {Compacted,$2.src}
(W)     send.gtwy (1|M0)         null     r240    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13216:
(W)     mov (16|M0)              null<1>:ud    0x4F86B758:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEF152C9B:ud                             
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
