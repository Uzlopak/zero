// As ocloc compiled a copy of shaders/qwen-vl/vl_resize.cl without intel_reqd_sub_group_size(8): default subgroup size, not hand-edited.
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
(W)     mov (8|M0)               r46.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r5.6<0;1,0>:d     r5.14<0;1,0>:uw  {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r46.1<0;1,0>:d    7:w               {Compacted,I@3}
(W)     mach (1|M0)              r3.0<1>:d     r5.6<0;1,0>:d     r5.7<0;1,0>:d    {$1.dst}
        add3 (16|M0)             r52.0<1>:d    r2.0<0;0>:d       r1.0<1;0>:uw      r4.0<0>:d        {I@2}
(W)     mul (1|M0)               r4.3<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@2}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r52.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L2712                  L2712                
L408:
(W)     mul (8|M0)               acc0.0<1>:ud  r52.0<1;1,0>:ud   0xAAAB:uw             
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r5.6<0;1,0>:d     0:w              
        mach (8|M0)              r2.0<1>:ud    r52.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
(W)     mul (8|M0)               acc0.0<1>:ud  r53.0<1;1,0>:ud   0xAAAB:uw             
        mach (8|M8)              r3.0<1>:ud    r53.0<1;1,0>:ud   0xAAAAAAAB:ud              {AccWrEn}
        shr (16|M0)              r50.0<1>:ud   r2.0<1;1,0>:ud    1:w               {I@1}
(~f1.0) goto (16|M0)                         L552                  L552                
L520:
        mov (16|M0)              r54.0<1>:d    -1:w                              
        goto (16|M0)                         L552                  L936                
L552:
        join (16|M0)                         L936                                
L568:
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r12.0<1>:f    r4.3<0;1,0>:f                    {@2,$3}
        mov (16|M0)              r8.0<1>:f     r50.0<1;1,0>:ud                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$3.dst}
(W)     mad (1|M0)               r15.0<1>:f    r12.0<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r6.4<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r18.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r16.0<1>:f    r8.0<1;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.6<0;1,0>:d     -r6.4<0;1,0>:d   {I@2}
        add (16|M0)              r18.0<1>:d    r50.0<1;1,0>:d    -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r20.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r24.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r25.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r30.0<1>:f    r20.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       r30.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      -r24.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r38.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r42.0<1>:ud   r38.0<1;1,0>:f                   {A@1}
        add (16|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r20.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r5.12<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r43.0<1;1,0>:d    r5.12<0;1,0>:uw 
        mach (8|M8)              r43.0<1>:d    r43.0<1;1,0>:d    r5.6<0;1,0>:d    {Compacted}
        add (16|M0)              r44.0<1>:d    r50.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r44.0<1;1,0>:ud   r5.6<0;1,0>:ud   {I@1}
(~f0.1) sel (16|M0)              r48.0<1>:d    r5.6<0;1,0>:d     0:w              
        add3 (16|M0)             r54.0<1>:d    r50.0<1;0>:d      -r42.0<1;0>:d     -r48.0<1>:d      {I@1}
L936:
        join (16|M0)                         L2712                                
L952:
(~f1.0) goto (16|M0)                         L1000                  L1000                
L968:
        mov (16|M0)              r56.0<1>:d    -1:w                              
        goto (16|M0)                         L1000                  L1360                
L1000:
        join (16|M0)                         L1360                                
L1016:
(W)     mul (1|M0)               r2.0<1>:d     r5.6<0;1,0>:d     3:w               {Compacted}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r4.3<1>:f     r2.0<0;1,0>:ud                   {Compacted,A@1}
(W)     mov (1|M0)               r14.0<1>:f    0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r12.0<1>:f    r4.3<0;1,0>:f                    {@2,$4}
        mov (16|M0)              r8.0<1>:f     r52.0<1;1,0>:ud                  {Compacted}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r15.0<1>:f    r12.0<0;0>:f      r14.0<0;0>:f      r12.0<0>:f       {Compacted,F@2}
(W)     mov (1|M0)               r6.4<1>:ud    r4.3<0;1,0>:f                   
        mov (16|M0)              r18.0<1>:ud   r8.0<1;1,0>:f                    {F@2}
        mul (16|M0)              r16.0<1>:f    r8.0<1;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r2.0<0;1,0>:d     -r6.4<0;1,0>:d   {Compacted,I@2}
        add (16|M0)              r18.0<1>:d    r52.0<1;1,0>:d    -r18.0<1;1,0>:d  {Compacted,I@2}
        mov (16|M0)              r22.0<1>:ud   r16.0<1;1,0>:f                   {F@1}
(W)     mov (1|M0)               r24.0<1>:f    r7.0<0;1,0>:ud                   {Compacted,I@3}
        mov (16|M0)              r25.0<1>:f    r18.0<1;1,0>:ud                  {Compacted,I@2}
        mov (16|M0)              r30.0<1>:f    r22.0<1;1,0>:ud                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   r8.0<1;0>:f       r30.0<1;0>:f      -r4.3<0>:f       {Compacted,F@1}
        mad (16|M0)              acc2.0<1>:f   r25.0<1;0>:f      r30.0<1;0>:f      -r24.0<0>:f      {Compacted}
        add (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   acc2.0<1;1,0>:f 
        mul (16|M0)              r38.0<1>:f    r15.0<0;1,0>:f    acc0.0<1;1,0>:f 
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
        mov (16|M0)              r40.0<1>:ud   r38.0<1;1,0>:f                   {A@1}
        add (16|M0)              r42.0<1>:d    r40.0<1;1,0>:d    r22.0<1;1,0>:d   {Compacted,I@1}
(W)     mul (8|M0)               acc0.0<1>:d   r42.0<1;1,0>:d    r2.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r42.0<1>:d    r42.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r43.0<1;1,0>:d    r2.0<0;1,0>:uw  
        mach (8|M8)              r43.0<1>:d    r43.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted}
        add (16|M0)              r42.0<1>:d    r52.0<1;1,0>:d    -r42.0<1;1,0>:d  {Compacted,I@1}
        cmp (16|M0)   (ge)f1.1   r44.0<1>:ud   r42.0<1;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
        add3 (16|M0)             r56.0<1>:d    r40.0<1;0>:d      r22.0<1;0>:d      -r44.0<1>:d      {I@1}
L1360:
        join (16|M0)                         L2712                                
L1376:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r6.3<0;1,0>:d     0:w              
(W)     mov (1|M0)               r47.0<1>:d    r5.2<0;1,0>:d                   
(W)     mov (1|M0)               r47.1<1>:d    r5.3<0;1,0>:d                   
(f0.1)  sel (16|M0)              r58.0<1>:d    r54.0<1;1,0>:d    r56.0<1;1,0>:d   {Compacted,I@5}
        shl (16|M0)              r10.0<1>:d    r58.0<1;1,0>:d    1:w               {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@1}
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M8)              r19.1<2>:ud   r21.0<1;0>:ud     r11.0<1;0>:ud     r5.1<0>:ud       {I@2}
        mov (8|M8)               r19.0<2>:d    r15.0<1;1,0>:d                  
(W&f0.1) sel (1|M0)              r2.0<1>:d     r5.4<0;1,0>:d     r5.5<0;1,0>:d   
        send.ugm (16|M0)         r22      r17     null:0  0x0            0x08401580           {A@2,$5} // wr:4+0, rd:4; load.ugm.d32x2.a64
        sel (16|M0)   (ge)f0.0   r26.0<1>:d    r22.0<1;1,0>:d    0:w               {Compacted,$5.dst}
        sel (16|M0)   (lt)f0.0   r60.0<1>:d    r26.0<1;1,0>:d    r2.0<0;1,0>:d    {Compacted,I@1}
        add (16|M0)              r28.0<1>:d    r2.0<0;1,0>:d     -r60.0<1;1,0>:d  {Compacted,I@1}
        sel (16|M0)   (ge)f0.0   r32.0<1>:d    r24.0<1;1,0>:d    0:w               {Compacted}
        sel (16|M0)   (lt)f0.0   r30.0<1>:ud   r6.2<0;1,0>:ud    r28.0<1;1,0>:ud  {Compacted,I@2}
        sel (16|M0)   (lt)f0.0   r62.0<1>:d    r32.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted,I@1}
        cmp (16|M0)   (gt)f0.0   null<1>:d     r62.0<1;1,0>:d    0:w               {Compacted,I@1}
(f0.0)  goto (16|M0)                         L1704                  L1704                
L1672:
        mov (16|M0)              r64.0<1>:d    0:w                              
        goto (16|M0)                         L1704                  L2560                
L1704:
        join (16|M0)                         L2560                                
L1720:
(W)     mul (8|M0)               acc0.0<1>:d   r58.0<1;1,0>:d    r6.4<0;1,0>:uw   {Compacted}
        mach (8|M0)              r68.0<1>:d    r58.0<1;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r59.0<1;1,0>:d    r6.4<0;1,0>:uw  
        mach (8|M8)              r69.0<1>:d    r59.0<1;1,0>:d    r6.2<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r54.0<1;1,0>:d    r6.2<0;1,0>:uw   {Compacted}
        mach (8|M0)              r70.0<1>:d    r54.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r55.0<1;1,0>:d    r6.2<0;1,0>:uw  
        mach (8|M8)              r71.0<1>:d    r55.0<1;1,0>:d    r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r56.0<1;1,0>:d    r6.0<0;1,0>:uw   {Compacted}
        mul (16|M0)              r66.0<1>:d    r50.0<1;1,0>:d    -3:w               {Compacted}
        mov (16|M0)              r74.0<1>:f    2.938736e-39:f                               {Compacted}
        mach (8|M0)              r72.0<1>:d    r56.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r57.0<1;1,0>:d    r6.0<0;1,0>:uw  
(W)     mov (1|M0)               r47.2<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r47.3<1>:d    r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r47.4<1>:d    0:w                              
        mach (8|M8)              r73.0<1>:d    r57.0<1;1,0>:d    r6.0<0;1,0>:d    {Compacted}
L1904:
(f0.1)  goto (16|M0)                         L1992                  L1992                
L1920:
        add (16|M0)              r2.0<1>:d     r60.0<1;1,0>:d    r47.4<0;1,0>:d   {Compacted,I@3}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r6.0<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.0<0;1,0>:uw  
        mach (8|M8)              r3.0<1>:d     r3.0<1;1,0>:d     r6.0<0;1,0>:d    {Compacted}
        add (16|M0)              r76.0<1>:d    r2.0<1;1,0>:d     r70.0<1;1,0>:d   {Compacted,I@1}
        goto (16|M0)                         L1992                  L2064                
L1992:
        join (16|M0)                         L2064                                
L2008:
        add (16|M0)              r2.0<1>:d     r60.0<1;1,0>:d    r47.4<0;1,0>:d   {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r2.0<1;1,0>:d     r6.2<0;1,0>:uw   {Compacted,I@1}
        mach (8|M0)              r2.0<1>:d     r2.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
(W)     mul (8|M8)               acc0.0<1>:d   r3.0<1;1,0>:d     r6.2<0;1,0>:uw  
        mach (8|M8)              r3.0<1>:d     r3.0<1;1,0>:d     r6.1<0;1,0>:d    {Compacted}
        add (16|M0)              r76.0<1>:d    r72.0<1;1,0>:d    r2.0<1;1,0>:d    {Compacted,I@1}
L2064:
        join (16|M0)                         L2512                                
L2080:
        add3 (16|M0)             r2.0<1>:d     r76.0<1;0>:d      r66.0<1;0>:d      r52.0<1>:d       {I@2}
        addc (8|M0)              r7.0<1>:ud    r47.2<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r8.0<1>:ud    r47.2<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn}
        add (8|M0)               r23.1<2>:ud   r9.0<1;1,0>:ud    r47.3<0;1,0>:ud  {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r68.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r23.0<2>:d    r7.0<1;1,0>:d                   
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r12.0<1>:ud   r69.0<1;1,0>:ud   r47.4<0;1,0>:ud  {AccWrEn}
        add (8|M8)               r25.1<2>:ud   r10.0<1;1,0>:ud   r47.3<0;1,0>:ud  {I@5}
        shl (16|M0)              r18.0<1>:d    r11.0<1;1,0>:d    2:w               {Compacted,I@2}
        mov (8|M8)               r17.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r20.0<1>:ud   r18.0<1;1,0>:ud   r47.0<0;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (16|M0)              r11.0<1>:ud   r11.0<1;1,0>:ud   30:w              
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r21.0<1>:ud   r19.0<1;1,0>:ud   r47.0<0;1,0>:ud  {AccWrEn}
        mov (8|M8)               r25.0<2>:d    r8.0<1;1,0>:d                   
        or (16|M0)               r16.0<1>:d    r16.0<1;1,0>:d    r11.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r28      r23     null:0  0x0            0x08200980           {A@3,$6} // wr:4+0, rd:2; load.ugm.d8u32.a64
        add3 (8|M0)              r30.1<2>:ud   r22.0<1;0>:ud     r16.0<1;0>:ud     r47.1<0>:ud      {I@2}
        add3 (8|M8)              r32.1<2>:ud   r27.0<1;0>:ud     r17.0<1;0>:ud     r47.1<0>:ud      {I@2}
        mov (8|M0)               r30.0<2>:d    r20.0<1;1,0>:d                  
        mov (8|M8)               r32.0<2>:d    r21.0<1;1,0>:d                  
(W)     add (1|M0)               r47.4<1>:d    r47.4<0;1,0>:d    1:w              
        send.ugm (16|M0)         r34      r30     null:0  0x0            0x08200580           {A@2,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r47.4<0;1,0>:d    r62.0<1;1,0>:d   {I@1}
        mov (16|M0)              r36.0<1>:uw   r28.0<4;1,0>:ub                  {$6.dst}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (16|M0)              r34.0<1>:d    r34.0<1;1,0>:d    r36.0<1;1,0>:uw  {I@1}
        add (16|M0)              r74.0<1>:d    r74.0<1;1,0>:d    r34.0<1;1,0>:d   {Compacted,A@1}
(f1.1)  goto.b (16|M0)                       L2512                  L1904                
L2512:
        join (16|M0)                         L2560                                
L2528:
        asr (16|M0)              r2.0<1>:d     r74.0<1;1,0>:d    22:w               {Compacted,I@3}
        sel (16|M0)   (ge)f0.0   r7.0<1>:d     r2.0<1;1,0>:d     0:w               {Compacted,I@1}
        sel (16|M0)   (lt)f0.0   r64.0<1>:ud   r7.0<1;1,0>:ud    0xFF:uw              {I@1}
L2560:
        join (16|M0)                         L2712                                
L2576:
        addc (8|M0)              r2.0<1>:ud    r4.6<0;1,0>:ud    r52.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (16|M0)              r13.0<1>:ud   r64.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r4.6<0;1,0>:ud    r53.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r8.1<2>:ud    r7.0<1;1,0>:ud    r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r8.0<2>:d     r2.0<1;1,0>:d                   
        add (8|M8)               r10.1<2>:ud   r12.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         null     r8      r13:2   0x0            0x08000984           {A@1,$8} // wr:4+2, rd:0; store.ugm.d8u32.a64
L2712:
        join (16|M0)                         L2728                                
L2728:
(W)     mov (8|M0)               r127.0<1>:f   r46.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2752:
(W)     mov (16|M0)              null<1>:ud    0xF1B0C3A5:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEFEE1DF6:ud                             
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
