// moe_top(all_logits, all_routes, experts, used): the used largest of experts <= 256 logits (lower index wins a
// tie) and their renormalized softmax weights; one subgroup of 16 per token. Baseline moe_top.cl. Lane L keeps
// logits L, L + 16, ... in r68-r106; each round scans them with bitwise conditions and selects, no branches.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mov (8|M0)               r70.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r70.1<0;1,0>:ud   r1.8<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r3.0<1>:ud    r70.1<0;1,0>:ud   r1.4<0;1,0>:ud   {AccWrEn}
(W)     mov (8|M0)               r126.0<1>:w   0x76543210:v                              
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (8|M0)               r126.8<1>:w   r126.0<1;1,0>:w   8:w               {I@2}
(W)     shl (1|M0)               r4.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r4.0<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r2.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted}
(W)     add (1|M0)               r4.2<1>:d     r1.4<0;1,0>:d     -1:w              
(W)     or (1|M0)                r2.1<1>:d     r2.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r4.0<1>:ud    r4.1<0;1,0>:ud    r1.0<0;1,0>:ud   {AccWrEn}
        mov (16|M0)              r54.0<1>:d    r126.0<1;1,0>:uw                
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        add (16|M0)              r52.0<1>:d    r54.0<1;1,0>:d    16:w               {Compacted,I@2}
(W)     add3 (1|M0)              r4.1<1>:ud    r2.0<0;0>:ud      r2.1<0;0>:ud      r1.1<0>:ud       {I@2}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r54.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r78.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        or (16|M0)               r50.0<1>:d    r54.0<1;1,0>:d    32:w               {Compacted}
        add (8|M0)               r76.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r79.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r52.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r77.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r68.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r48.0<1>:d    r54.0<1;1,0>:d    48:w               {Compacted}
        add (8|M0)               r66.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r69.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r50.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r67.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r20.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r46.0<1>:d    r54.0<1;1,0>:d    64:w               {Compacted}
        add (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r21.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r48.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r19.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r16.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r44.0<1>:d    r54.0<1;1,0>:d    80:w               {Compacted}
        add (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r17.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r46.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r8.0<1>:ud    r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r42.0<1>:d    r54.0<1;1,0>:d    96:w               {Compacted}
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r9.0<1>:ud    r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r44.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r7.0<1>:ud    acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r12.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r40.0<1>:d    r54.0<1;1,0>:d    112:w               {Compacted}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r13.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r42.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r56.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r38.0<1>:d    r54.0<1;1,0>:d    128:w               {Compacted}
        add (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r57.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r40.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r23.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r60.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r36.0<1>:d    r54.0<1;1,0>:d    144:w               {Compacted}
        add (8|M0)               r58.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r61.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r38.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r59.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r64.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r34.0<1>:d    r54.0<1;1,0>:d    160:w               {Compacted}
        add (8|M0)               r62.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r65.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r36.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r63.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r74.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r32.0<1>:d    r54.0<1;1,0>:d    176:w               {Compacted}
        add (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r75.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r34.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r73.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r82.0<1>:ud   r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r30.0<1>:d    r54.0<1;1,0>:d    192:w               {Compacted}
        add (8|M0)               r80.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r83.0<1>:ud   r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r32.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r81.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r108.0<1>:ud  r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r28.0<1>:d    r54.0<1;1,0>:d    208:w               {Compacted}
        add (8|M0)               r84.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r109.0<1>:ud  r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r30.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r85.0<1>:ud   acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r112.0<1>:ud  r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (16|M0)               r26.0<1>:d    r54.0<1;1,0>:d    224:w               {Compacted}
        add (8|M0)               r110.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r113.0<1>:ud  r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r28.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r111.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r116.0<1>:ud  r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (16|M0)              r24.0<1>:d    r54.0<1;1,0>:d    240:w               {Compacted}
        add (8|M0)               r114.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r117.0<1>:ud  r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r26.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r115.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r120.0<1>:ud  r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r1.5<0;1,0>:d     0:w              
        add (8|M0)               r118.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r121.0<1>:ud  r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        sel (16|M0)   (lt)f0.0   r2.0<1>:ud    r24.0<1;1,0>:ud   r4.2<0;1,0>:ud   {Compacted}
        shl (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        add (8|M8)               r119.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M0)              r124.0<1>:ud  r4.0<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r2.0<1>:d     r70.1<0;1,0>:d    1:w               {Compacted}
        add (8|M0)               r122.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
        addc (8|M8)              r125.0<1>:ud  r4.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r4.0<1>:ud    r70.1<0;1,0>:ud   31:w              
        add (8|M8)               r123.0<1>:ud  acc0.0<1;1,0>:ud  r4.1<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.0<0;1,0>:ud    r1.10<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r3.0<1>:ud    r2.0<0;1,0>:ud    r1.5<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r1.5<0;1,0>:ud    r4.0<0;1,0>:uw   {I@5}
(W)     mach (1|M0)              r4.0<1>:d     r1.5<0;1,0>:ud    r4.0<0;1,0>:d   
(W)     shl (1|M0)               r4.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     add (1|M0)               r4.0<1>:d     r3.0<0;1,0>:d     r4.0<0;1,0>:d    {Compacted,I@2}
(W)     addc (1|M0)              r127.0<1>:ud  r4.1<0;1,0>:ud    r1.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r2.1<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r2.0<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               r127.2<1>:ud  r127.0<0;1,0>:ud                 {I@3}
(W)     mov (1|M0)               r127.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r127.5<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@3}
(W)     mov (1|M0)               r127.4<1>:ud  r127.0<0;1,0>:ud                 {I@2}
(W)     add3 (1|M0)              r127.3<1>:ud  r127.4<0;0>:ud    r127.5<0;0>:ud    r1.3<0>:ud       {I@1}
// Skip a token past the grid (none in practice).
(~f0.1) goto (16|M0)                         L1832                  L1832                
L1792:
(W)     mov (1|M0)               r127.0<1>:ud  0x0:ud                             
        mov (16|M0)              r22.0<1>:f    0.0:f                               {Compacted}
        goto (16|M0)                         L1832                  L7312                
L1832:
        join (16|M0)                         L7312                                
L1848:
        mov (8|M0)               r2.0<2>:d     r78.0<1;1,0>:d                  
        mov (8|M8)               r4.0<2>:d     r79.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r76.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r77.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f0.1   null<1>:d     r48.0<1;1,0>:ud   r1.4<0;1,0>:ud  
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r106     r2      null:0  0x0            0x08200580           {A@2,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r68.0<1;1,0>:d                   {$0.src}
        mov (8|M8)               r4.0<2>:d     r69.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r66.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r67.0<1;1,0>:d                  
        cmp (16|M0)   (gt)f0.0   null<1>:d     r1.4<0;1,0>:ud    r54.0<1;1,0>:ud 
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r104     r2      null:0  0x0            0x08200580           {A@2,$1} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r20.0<1;1,0>:d                   {$1.src}
        mov (8|M8)               r4.0<2>:d     r21.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r18.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r19.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.1   null<1>:d     r52.0<1;1,0>:ud   r1.4<0;1,0>:ud  
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r102     r2      null:0  0x0            0x08200580           {A@2,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r16.0<1;1,0>:d                   {$2.src}
        mov (8|M8)               r4.0<2>:d     r17.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r14.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r15.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r50.0<1;1,0>:ud   r1.4<0;1,0>:ud  
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r100     r2      null:0  0x0            0x08200580           {A@2,$3} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r8.0<1;1,0>:d                    {$3.src}
        mov (8|M8)               r4.0<2>:d     r9.0<1;1,0>:d                   
        mov (8|M0)               r2.1<2>:d     r6.0<1;1,0>:d                   
        mov (8|M8)               r4.1<2>:d     r7.0<1;1,0>:d                   
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r98      r2      null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r12.0<1;1,0>:d                   {$4.src}
        mov (8|M8)               r4.0<2>:d     r13.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r10.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r11.0<1;1,0>:d                  
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r96      r2      null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r56.0<1;1,0>:d                   {$5.src}
        mov (8|M8)               r4.0<2>:d     r57.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r22.0<1;1,0>:d                   {F@1}
        mov (8|M8)               r4.1<2>:d     r23.0<1;1,0>:d                  
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r94      r2      null:0  0x0            0x08200580           {A@1,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r60.0<1;1,0>:d                   {$6.src}
        mov (8|M8)               r4.0<2>:d     r61.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r58.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r59.0<1;1,0>:d                  
(f0.0)  sel (16|M0)              r20.0<1>:f    r106.0<1;1,0>:f   -inf:f               {Compacted,$0.dst}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r92      r2      null:0  0x0            0x08200580           {A@1,$7} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r64.0<1;1,0>:d                   {$7.src}
        mov (8|M8)               r4.0<2>:d     r65.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r62.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r63.0<1;1,0>:d                  
(f1.1)  sel (16|M0)              r18.0<1>:f    r104.0<1;1,0>:f   -inf:f               {Compacted,$1.dst}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r90      r2      null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r74.0<1;1,0>:d                   {$8.src}
        mov (8|M8)               r4.0<2>:d     r75.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r72.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r73.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.1   null<1>:d     r44.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r88      r2      null:0  0x0            0x08200580           {A@2,$9} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r82.0<1;1,0>:d                   {$9.src}
        mov (8|M8)               r4.0<2>:d     r83.0<1;1,0>:d                  
        mov (8|M0)               r2.1<2>:d     r80.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r81.0<1;1,0>:d                  
(f0.1)  sel (16|M0)              r14.0<1>:f    r100.0<1;1,0>:f   -inf:f               {Compacted,$3.dst}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r86      r2      null:0  0x0            0x08200580           {A@1,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r108.0<1;1,0>:d                  {$10.src}
        mov (8|M8)               r4.0<2>:d     r109.0<1;1,0>:d                 
        mov (8|M0)               r2.1<2>:d     r84.0<1;1,0>:d                  
        mov (8|M8)               r4.1<2>:d     r85.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f0.1   null<1>:d     r40.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r84      r2      null:0  0x0            0x08200580           {A@2,$11} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r112.0<1;1,0>:d                  {$11.src}
        mov (8|M8)               r4.0<2>:d     r113.0<1;1,0>:d                 
        mov (8|M0)               r2.1<2>:d     r110.0<1;1,0>:d                 
        mov (8|M8)               r4.1<2>:d     r111.0<1;1,0>:d                 
(f1.1)  sel (16|M0)              r10.0<1>:f    r96.0<1;1,0>:f    -inf:f               {Compacted,$5.dst}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r82      r2      null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r116.0<1;1,0>:d                  {$12.src}
        mov (8|M8)               r4.0<2>:d     r117.0<1;1,0>:d                 
        mov (8|M0)               r2.1<2>:d     r114.0<1;1,0>:d                 
        mov (8|M8)               r4.1<2>:d     r115.0<1;1,0>:d                 
        cmp (16|M0)   (lt)f1.1   null<1>:d     r36.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r78      r2      null:0  0x0            0x08200580           {A@2,$13} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r120.0<1;1,0>:d                  {$13.src}
        mov (8|M8)               r4.0<2>:d     r121.0<1;1,0>:d                 
        mov (8|M0)               r2.1<2>:d     r118.0<1;1,0>:d                 
        mov (8|M8)               r4.1<2>:d     r119.0<1;1,0>:d                 
(f0.1)  sel (16|M0)              r6.0<1>:f     r92.0<1;1,0>:f    -inf:f               {Compacted,$7.dst}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r76      r2      null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r2.0<2>:d     r124.0<1;1,0>:d                  {$14.src}
        mov (8|M8)               r4.0<2>:d     r125.0<1;1,0>:d                 
        mov (8|M0)               r2.1<2>:d     r122.0<1;1,0>:d                 
        mov (8|M8)               r4.1<2>:d     r123.0<1;1,0>:d                 
        cmp (16|M0)   (lt)f0.1   null<1>:d     r32.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
// Load one of the lane's 16 logits (index clamped to experts - 1; past the end it becomes -inf).
        send.ugm (16|M0)         r68      r2      null:0  0x0            0x08200580           {A@2,$15} // wr:4+0, rd:2; load.ugm.d32.a64
(f1.1)  sel (16|M0)              r60.0<1>:f    r88.0<1;1,0>:f    -inf:f               {Compacted,$9.dst}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r28.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.0)  sel (16|M0)              r16.0<1>:f    r102.0<1;1,0>:f   -inf:f               {Compacted,$2.dst}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r42.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r46.0<1;1,0>:ud   r1.4<0;1,0>:ud  
(f1.0)  sel (16|M0)              r8.0<1>:f     r94.0<1;1,0>:f    -inf:f               {Compacted,$6.dst}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r34.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f0.0)  sel (16|M0)              r12.0<1>:f    r98.0<1;1,0>:f    -inf:f               {Compacted,$4.dst}
(f0.1)  sel (16|M0)              r56.0<1>:f    r84.0<1;1,0>:f    -inf:f               {Compacted,$11.dst}
        cmp (16|M0)   (lt)f0.1   null<1>:d     r24.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.0)  sel (16|M0)              r58.0<1>:f    r86.0<1;1,0>:f    -inf:f               {Compacted,$10.dst}
        cmp (16|M0)   (lt)f1.0   null<1>:d     r26.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r38.0<1;1,0>:ud   r1.4<0;1,0>:ud  
(W)     mov (16|M0)              r74.0<1>:f    -inf:f                               {Compacted}
(f0.0)  sel (16|M0)              r62.0<1>:f    r90.0<1;1,0>:f    -inf:f               {Compacted,$8.dst}
        cmp (16|M0)   (lt)f0.0   null<1>:d     r30.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.1)  sel (16|M0)              r64.0<1>:f    r78.0<1;1,0>:f    -inf:f               {Compacted,$13.dst}
(f0.0)  sel (16|M0)              r66.0<1>:f    r82.0<1;1,0>:f    -inf:f               {Compacted,$12.dst}
        sync.nop                             null                             {Compacted,$15.src}
(f1.0)  sel (16|M0)              r4.0<1>:f     r76.0<1;1,0>:f    -inf:f               {Compacted,$14.dst}
(f0.1)  sel (16|M0)              r2.0<1>:f     r68.0<1;1,0>:f    -inf:f               {Compacted,$15.dst}
        cmp (16|M0)   (ne)f0.1   null<1>:f     r20.0<1;1,0>:f    -inf:f               {I@4}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:f     r20.0<1;1,0>:f    r20.0<1;1,0>:f  
(f0.1)  cmp (16|M0)   (gt)f0.1   null<1>:d     r1.4<0;1,0>:ud    r54.0<1;1,0>:ud  {F@1}
(f0.1)  sel (16|M0)              r116.0<1>:f   r106.0<1;1,0>:f   -inf:f               {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r18.0<1;1,0>:f    r116.0<1;1,0>:f   {F@1}
(f0.1)  sel (16|M0)              r22.0<1>:d    r54.0<1;1,0>:d    -1:w               {Compacted}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r52.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.1)  mov (16|M0)              r116.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r16.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r52.0<1;1,0>:f                   {Compacted,I@2}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r50.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.0)  mov (16|M0)              r116.0<1>:f   r102.0<1;1,0>:f                  {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r14.0<1;1,0>:f    r116.0<1;1,0>:f   {Compacted,F@1}
(f1.0)  mov (16|M0)              r22.0<1>:f    r50.0<1;1,0>:f                   {Compacted}
(f0.0)  cmp (16|M0)   (lt)f0.0   null<1>:d     r48.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f0.0)  mov (16|M0)              r116.0<1>:f   r100.0<1;1,0>:f                  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r12.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f0.0)  mov (16|M0)              r22.0<1>:f    r48.0<1;1,0>:f                   {Compacted}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r46.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.1)  mov (16|M0)              r116.0<1>:f   r98.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r10.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r46.0<1;1,0>:f                   {Compacted}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.0)  mov (16|M0)              r116.0<1>:f   r96.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r8.0<1;1,0>:f     r116.0<1;1,0>:f   {Compacted,A@1}
(f1.0)  mov (16|M0)              r22.0<1>:f    r44.0<1;1,0>:f                   {Compacted}
(f0.0)  cmp (16|M0)   (lt)f0.0   null<1>:d     r42.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f0.0)  mov (16|M0)              r116.0<1>:f   r94.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r6.0<1;1,0>:f     r116.0<1;1,0>:f   {A@1}
(f0.0)  mov (16|M0)              r22.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r40.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.1)  mov (16|M0)              r116.0<1>:f   r92.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r62.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r38.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.0)  mov (16|M0)              r116.0<1>:f   r90.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r60.0<1;1,0>:f    r116.0<1;1,0>:f   {Compacted,A@1}
(f1.0)  mov (16|M0)              r22.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
(f0.0)  cmp (16|M0)   (lt)f0.0   null<1>:d     r36.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f0.0)  mov (16|M0)              r116.0<1>:f   r88.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r58.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f0.0)  mov (16|M0)              r22.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r34.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.1)  mov (16|M0)              r116.0<1>:f   r86.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r56.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r32.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.0)  mov (16|M0)              r116.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r66.0<1;1,0>:f    r116.0<1;1,0>:f   {Compacted,A@1}
(f1.0)  mov (16|M0)              r22.0<1>:f    r32.0<1;1,0>:f                   {Compacted}
(f0.0)  cmp (16|M0)   (lt)f0.0   null<1>:d     r30.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f0.0)  mov (16|M0)              r116.0<1>:f   r82.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:f     r64.0<1;1,0>:f    r116.0<1;1,0>:f   {A@1}
(f0.0)  mov (16|M0)              r22.0<1>:f    r30.0<1;1,0>:f                   {Compacted}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r28.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.1)  mov (16|M0)              r116.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:f     r4.0<1;1,0>:f     r116.0<1;1,0>:f   {A@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r28.0<1;1,0>:f                   {Compacted}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r26.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f1.0)  mov (16|M0)              r116.0<1>:f   r76.0<1;1,0>:f                   {Compacted}
        cmp (16|M0)   (gt)f0.0   null<1>:f     r2.0<1;1,0>:f     r116.0<1;1,0>:f   {Compacted,A@1}
(f1.0)  mov (16|M0)              r22.0<1>:f    r26.0<1;1,0>:f                   {Compacted}
(f0.0)  cmp (16|M0)   (lt)f0.0   null<1>:d     r24.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(f0.0)  mov (16|M0)              r116.0<1>:f   r68.0<1;1,0>:f                   {Compacted}
        mov (16|M0)              r74.0<1>:f    r116.0<1;1,0>:f                   {Compacted,F@1}
// Banks: the running maximum and its index live in r116 and r117, as banks 10 and 11 hold no compared block.
// Lanes 0-7 of the maximum come from r116: r74 and r75, its copy, share a bank.
(W)     sel (8|M0)    (ge)f0.0   r74.0<1>:f    r116.0<1;1,0>:f   r75.0<1;1,0>:f   {F@1}
(f0.0)  mov (16|M0)              r22.0<1>:f    r24.0<1;1,0>:f                   {Compacted}
(W)     mov (4|M0)               r71.0<1>:ud   r74.4<1;1,0>:ud                  {F@2}
(W)     sel (4|M0)    (ge)f0.0   r74.0<1>:f    r74.0<1;1,0>:f    r71.0<1;1,0>:f   {I@1}
(W)     mov (2|M0)               r71.0<1>:ud   r74.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r71.0<1>:f    r74.0<1;1,0>:f    r71.0<1;1,0>:f   {I@1}
(W)     sel (1|M0)    (ge)f0.0   r127.1<1>:f   r71.0<0;1,0>:f    r71.1<0;1,0>:f   {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:f     r116.0<1;1,0>:f    r127.1<0;1,0>:f  {F@1}
(W)     mov (16|M0)              r71.0<1>:f    -qnan(0x3FFFFF):f                              
(f1.1)  sel (16|M0)              r71.0<1>:d    r22.0<1;1,0>:d    -1:w               {Compacted,F@1}
(W)     sel (8|M0)    (lt)f0.0   r71.0<1>:ud   r71.0<1;1,0>:ud   r72.0<1;1,0>:ud  {I@1}
(W)     sel (4|M0)    (lt)f0.0   r71.0<1>:ud   r71.0<1;1,0>:ud   r71.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r127.6<1>:ud  r71.0<1;1,0>:ud   r71.2<1;1,0>:ud  {I@1}
(W)     add (1|M0)               r71.2<1>:f    r127.1<0;1,0>:f   -r127.1<0;1,0>:f {I@1}
(W)     sel (1|M0)    (lt)f0.0   r71.1<1>:d    r127.6<0;1,0>:ud  r127.7<0;1,0>:ud
(W)     mul (1|M0)               r71.0<1>:f    r71.2<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (lt)f0.0   null<1>:f     r71.2<0;1,0>:f    -105.0:f              
(W)     rndz (1|M0)              r72.0<1>:f    r71.0<0;1,0>:f                   {Compacted,F@2}
(W)     mov (1|M0)               r71.0<1>:f    0xBF317200:f                              
(W)     math.exp (1|M0)          r73.0<1>:f    r72.0<0;1,0>:f                   {@2,$0}
(W)     mad (1|M0)               r71.3<1>:f    r71.2<0;0>:f      r71.0<0;0>:f      r72.0<0>:f       {F@1}
(W)     mov (1|M0)               r71.0<1>:f    0xB5BFBE8E:f                              
(W)     cmp (1|M0)    (gt)f1.1   null<1>:f     r71.2<0;1,0>:f    105.0:f              
(W)     mad (1|M0)               r71.0<1>:f    r71.3<0;0>:f      r71.0<0;0>:f      r72.0<0>:f       {Compacted,F@2}
(W)     mul (1|M0)               r72.1<1>:f    r71.0<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r73.1<1>:f    r72.1<0;1,0>:f                   {@1,$1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mul (1|M0)               r71.0<1>:f    r73.0<0;1,0>:f    r73.1<0;1,0>:f   {Compacted,$0.dst}
(W&~f0.0) sel (1|M0)             r71.0<1>:f    r71.0<0;1,0>:f    0.0:f               {F@1}
        cmp (16|M0)   (eq)f0.0   null<1>:w     r126.0<1;1,0>:w   0:w               {F@1}
(W&~f1.1) sel (1|M0)             r127.0<1>:f   r71.0<0;1,0>:f    inf:f              
(f0.0)  sel (16|M0)              r22.0<1>:f    r127.0<0;1,0>:f   0.0:f               {Compacted,F@1}
(~f0.0) goto (16|M0)                         L4824                  L4824                
L4744:
(W)     add3 (1|M0)              r71.0<1>:ud   r127.4<0;0>:ud    r127.5<0;0>:ud    r1.3<0>:ud      
(W)     mov (1|M0)               r72.0<2>:d    r127.2<0;1,0>:d                 
(W)     mov (1|M0)               r72.1<2>:d    r71.0<0;1,0>:d                   {I@2}
(W)     mov (1|M0)               r71.0<1>:d    r71.1<0;1,0>:d                  
// Round 0: lane 0 stores the chosen expert index.
(W)     send.ugm (1|M0)          null     r72     r71:1   0x0            0x02008584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L4824:
        join (16|M0)                         L7312                                
L4840:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r1.5<0;1,0>:d     1:w              
(f1.0)  goto (16|M0)                         L7312                  L7312                
L4872:
(W)     mov (1|M0)               r71.2<1>:d    1:w                               {$2.src}
(W)     mov (1|M0)               r71.0<1>:f    r127.1<0;1,0>:f                  {Compacted}
// Loop over rounds 1..used-1: best logit after the previous choice, subgroup max and min index.
L4896:
// A second copy of the round's maximum and index, in r108: r71 shares a bank with r6 and r38, compared with them.
(W)     mov (2|M0)               r108.0<1>:ud  r71.0<1;1,0>:ud                  {A@1}
        cmp (16|M0)   (lt)f1.1   null<1>:d     r71.1<0;1,0>:ud   r54.0<1;1,0>:ud
(W)     mov (1|M0)               r71.6<1>:uw   0x1:uw                             
(W)     mov (16|M0)              r80.0<1>:ud   0xFF800000:ud                             
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r20.0<1;1,0>:f    r71.0<0;1,0>:f   {A@1}
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r71.6<0;1,0>:uw   0x0:uw              {I@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r20.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r71.6<0;1,0>:uw   0x0:uw             
        and (16|M0)   (ne)f1.0   null<1>:uw    acc2.0<1;1,0>:uw  acc0.0<1;1,0>:uw
        cmp (16|M0)   (gt)f1.1   null<1>:d     r50.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:f   r106.0<1;1,0>:f   -inf:f               {Compacted,A@2}
(f1.0)  sel (16|M0)              r116.0<1>:d   r54.0<1;1,0>:d    -1:w               {Compacted,$3.src}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r52.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r16.0<1;1,0>:f    r71.0<0;1,0>:f   {I@3}
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r18.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r16.0<1;1,0>:f    r71.0<0;1,0>:f  
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r18.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r18.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r52.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:f   r104.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r52.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r48.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r14.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r50.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r14.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r102.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r50.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r46.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r12.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r48.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r12.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r100.0<1;1,0>:f   acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r48.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r12.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r10.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r46.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r10.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r98.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r46.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r42.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r10.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r8.0<1;1,0>:f     r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r44.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r8.0<1;1,0>:f     r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r44.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r40.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r6.0<1;1,0>:f     r108.0<0;1,0>:f  {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r42.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r6.0<1;1,0>:f     r108.0<0;1,0>:f
(f1.1)  sel (16|M0)              acc0.0<1>:f   r94.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r42.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r38.0<1;1,0>:ud   r108.1<0;1,0>:ud {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r62.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r40.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r62.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r92.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r40.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r36.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r62.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r60.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r38.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r60.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r90.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r38.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r34.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r60.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r58.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r36.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r58.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r88.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r36.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r32.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r58.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r56.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r34.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r56.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r86.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r34.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r30.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r56.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r66.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r32.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r66.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r84.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r32.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r28.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r66.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r64.0<1;1,0>:f    r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r30.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r64.0<1;1,0>:f    r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r82.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r30.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.1   null<1>:d     r26.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r64.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:f     r4.0<1;1,0>:f     r71.0<0;1,0>:f   {I@1}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r28.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.1) cmp (16|M0)   (lt)f1.1   null<1>:f     r4.0<1;1,0>:f     r71.0<0;1,0>:f  
(f1.0)  sel (16|M0)              acc0.0<1>:f   r78.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (16|M0)              r116.0<1>:d   r28.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r24.0<1;1,0>:ud   r71.1<0;1,0>:ud  {F@1}
(f1.1)  cmp (16|M0)   (gt)f1.1   null<1>:f     r4.0<1;1,0>:f     acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:f     r2.0<1;1,0>:f     r71.0<0;1,0>:f   {I@1}
(f1.1)  cmp (16|M0)   (lt)f1.1   null<1>:d     r26.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@2}
(~f1.0) cmp (16|M0)   (lt)f1.0   null<1>:f     r2.0<1;1,0>:f     r71.0<0;1,0>:f  
(f1.1)  sel (16|M0)              acc0.0<1>:f   r76.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  cmp (16|M0)   (gt)f1.0   null<1>:f     r2.0<1;1,0>:f     acc0.0<1;1,0>:f 
(f1.1)  sel (16|M0)              r116.0<1>:d   r26.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted}
(f1.0)  cmp (16|M0)   (lt)f1.0   null<1>:d     r24.0<1;1,0>:ud   r1.4<0;1,0>:ud   {F@1}
(f1.0)  sel (16|M0)              acc0.0<1>:f   r68.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mov (16|M0)              r80.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
// The reductions below take their second side from a copy in r118: the halves of a pair share a bank.
// r80, not acc0, is the first side: it holds -inf for the lanes that are off.
(W)     mov (8|M0)               r118.0<1>:ud  r81.0<1;1,0>:ud                  {F@1}
(W)     sel (8|M0)    (ge)f0.0   r81.0<1>:f    r80.0<1;1,0>:f    r118.0<1;1,0>:f  {I@1}
(f1.0)  sel (16|M0)              r116.0<1>:d   r24.0<1;1,0>:d    r116.0<1;1,0>:d  {Compacted,I@2}
(W)     mov (4|M0)               r118.0<1>:ud  r81.4<1;1,0>:ud                  {F@1}
(W)     sel (4|M0)    (ge)f0.0   r81.0<1>:f    r81.0<1;1,0>:f    r118.0<1;1,0>:f  {I@1}
(W)     mov (2|M0)               r118.0<1>:ud  r81.2<1;1,0>:ud                  {F@1}
(W)     sel (2|M0)    (ge)f0.0   r80.0<1>:f    r81.0<1;1,0>:f    r118.0<1;1,0>:f  {I@1}
(W)     sel (1|M0)    (ge)f0.0   r71.3<1>:f    r80.0<0;1,0>:f    r80.1<0;1,0>:f   {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r71.3<0;1,0>:f   {F@1}
(W)     mov (16|M0)              r74.0<1>:ud   0xFFFFFFFF:ud                             
(f1.1)  sel (16|M0)              r74.0<1>:d    r116.0<1;1,0>:d   -1:w               {Compacted}
(W)     mov (8|M0)               r120.0<1>:ud  r75.0<1;1,0>:ud                  {I@1}
(W)     sel (8|M0)    (lt)f0.0   r72.0<1>:ud   r74.0<1;1,0>:ud   r120.0<1;1,0>:ud {I@1}
(W)     sel (4|M0)    (lt)f0.0   r71.4<1>:ud   r72.0<1;1,0>:ud   r72.4<1;1,0>:ud  {I@1}
(W)     sel (2|M0)    (lt)f0.0   r71.4<1>:ud   r71.4<1;1,0>:ud   r71.6<1;1,0>:ud  {I@1}
(W)     sel (1|M0)    (lt)f0.0   r71.1<1>:d    r71.4<0;1,0>:ud   r71.5<0;1,0>:ud  {I@1}
(W)     add (1|M0)               r71.5<1>:f    r71.3<0;1,0>:f    -r127.1<0;1,0>:f {I@1}
(W)     mul (1|M0)               r71.4<1>:f    r71.5<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     cmp (1|M0)    (lt)f1.1   null<1>:f     r71.5<0;1,0>:f    -105.0:f              
(W)     rndz (1|M0)              r72.0<1>:f    r71.4<0;1,0>:f                   {Compacted,F@2}
(W)     mov (1|M0)               r71.4<1>:ud   0xBF317200:ud                              {F@1}
(W)     math.exp (1|M0)          r73.0<1>:f    r72.0<0;1,0>:f                   {$4}
(W)     mad (1|M0)               r71.6<1>:f    r71.5<0;0>:f      r71.4<0;0>:f      r72.0<0>:f       {I@1}
(W)     mov (1|M0)               r71.4<1>:ud   0xB5BFBE8E:ud                              {F@1}
(W)     cmp (1|M0)    (gt)f1.0   null<1>:f     r71.5<0;1,0>:f    105.0:f              
(W)     mad (1|M0)               r71.4<1>:f    r71.6<0;0>:f      r71.4<0;0>:f      r72.0<0>:f       {I@1}
(W)     mul (1|M0)               r72.1<1>:f    r71.4<0;1,0>:f    1.442695e+00:f               {F@1}
(W)     math.exp (1|M0)          r73.1<1>:f    r72.1<0;1,0>:f                   {@1,$5}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mul (1|M0)               r71.4<1>:f    r73.0<0;1,0>:f    r73.1<0;1,0>:f   {$4.dst}
(W&~f1.1) sel (1|M0)             r71.4<1>:f    r71.4<0;1,0>:f    0.0:f               {F@1}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r71.2<0;1,0>:d    r54.0<1;1,0>:d   {F@1}
(W&~f1.0) sel (1|M0)             r71.4<1>:f    r71.4<0;1,0>:f    inf:f              
(W)     add (1|M0)               r127.0<1>:f   r127.0<0;1,0>:f   r71.4<0;1,0>:f   {Compacted,F@1}
(f1.1)  mov (16|M0)              r22.0<1>:f    r71.4<0;1,0>:f                   {Compacted}
(~f0.0) goto (16|M0)                         L7224                  L7224                
L7096:
(W)     shl (1|M0)               r71.4<1>:d    r71.2<0;1,0>:d    2:w               {F@1}
(W)     mov (1|M0)               r72.0<1>:ud   r127.2<0;1,0>:ud                
(W)     shr (1|M0)               r71.5<1>:ud   r71.2<0;1,0>:ud   30:w              
(W)     addc (1|M0)              r73.0<1>:ud   r72.0<0;1,0>:ud   r71.4<0;1,0>:ud  {AccWrEn,I@2}
(W)     mov (1|M0)               r72.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r72.1<2>:ud   r72.0<0;0>:ud     r127.3<0;0>:ud    r71.5<0>:ud      {I@1}
(W)     mov (1|M0)               r72.0<2>:f    r73.0<0;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r73.0<1>:d    r71.1<0;1,0>:d                   {F@1}
// Lane 0 stores the round's chosen expert index.
(W)     send.ugm (1|M0)          null     r72     r73:1   0x0            0x02008584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L7224:
        join (16|M0)                         L7312                                
L7240:
(W)     add (1|M0)               r71.2<1>:d    r71.2<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r71.2<0;1,0>:ud   r1.5<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L7312                  L7312                
L7288:
(W)     mov (1|M0)               r71.0<1>:f    r71.3<0;1,0>:f                   {Compacted}
// Next round.
(W)     jmpi                                 L4896                                
L7312:
        join (16|M0)                         L7328                                
L7328:
        cmp (16|M0)   (gt)f1.1   null<1>:d     r1.5<0;1,0>:ud    r54.0<1;1,0>:ud 
(~f1.1) goto (16|M0)                         L7816                  L7816                
L7360:
(W)     and (1|M0)    (eq)f1.0   r127.5<1>:d   r127.0<0;1,0>:d   2139095040:d              
(W)     mov (1|M0)               r127.1<1>:f   0x4F800000:f                               {Compacted}
        mov (16|M0)              r6.0<1>:d     r126.0<1;1,0>:uw                
(W&f1.0) sel (1|M0)              r127.1<1>:f   r127.1<0;1,0>:f   1.0:f               {F@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r127.5<0;1,0>:ud  0x64000000:ud              {A@1}
(W&~f1.0) sel (1|M0)             r127.4<1>:f   r127.1<0;1,0>:f   0x2F800000:f              
(W)     mul (1|M0)               r127.1<1>:f   r127.0<0;1,0>:f   r127.4<0;1,0>:f  {F@1}
(W)     math.inv (1|M0)          r127.1<1>:f   r127.1<0;1,0>:f                  {@1,$6}
        mul (16|M0)              acc0.0<1>:f   r127.1<0;1,0>:f   r22.0<1;1,0>:f   {Compacted,$6.dst}
(W)     and (1|M0)               r127.1<1>:d   r127.0<0;1,0>:d   8388607:d               {F@1}
        mul (16|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f   r127.4<0;1,0>:f  {Compacted}
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r127.1<0;1,0>:d   0:w               {I@1}
(W&~f0.1) cmp (16|M0) (eq)f0.1   null<1>:d     r127.5<0;1,0>:d   0:w              
(W)     not (1|M0)               f0.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:f     r22.0<1;1,0>:f    r127.0<0;1,0>:f  {I@1}
(W)     mov (1|M0)               r127.0<1>:ud  r127.2<0;1,0>:ud                 {F@1}
(~f0.0) sel (16|M0)              r14.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
        addc (8|M0)              r2.0<1>:ud    r1.5<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,F@1}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r1.5<0;1,0>:ud    r7.0<1;1,0>:ud   {AccWrEn}
        mov (8|M8)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (16|M0)              r12.0<1>:d    r2.0<1;1,0>:d     2:w               {Compacted,I@2}
        shl (16|M0)              r4.0<1>:d     r4.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r12.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     mov (1|M0)               r127.0<1>:ud  r127.2<0;1,0>:ud                
        or (16|M0)               r4.0<1>:d     r4.0<1;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r13.0<1;1,0>:ud   r127.0<0;1,0>:ud {AccWrEn,I@3}
        add3 (8|M0)              r6.1<2>:ud    r2.0<1;0>:ud      r4.0<1;0>:ud      r127.3<0>:ud     {I@2}
        mov (8|M8)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        add3 (8|M8)              r8.1<2>:ud    r2.0<1;0>:ud      r5.0<1;0>:ud      r127.3<0>:ud     {I@2}
        mov (8|M8)               r8.0<2>:d     r11.0<1;1,0>:d                  
// Lanes below used store their renormalized weight.
        send.ugm (16|M0)         null     r6      r14:2   0x0            0x08000584           {A@1,$7} // wr:4+2, rd:0; store.ugm.d32.a64
L7816:
        join (16|M0)                         L7832                                
L7832:
(W)     mov (8|M0)               r112.0<1>:f   r70.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7856:
(W)     mov (16|M0)              null<1>:ud    0x324B7CCF:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF73F8A53:ud                             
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
