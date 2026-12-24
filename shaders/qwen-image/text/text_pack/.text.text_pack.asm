// m rows of FP32 as INT16 activations for text_gemm. Args: x, words, m, k, stride, swiglu. A thread: one token, 32 channels.
// words, m16 = m rounded up to 16 and b = k / 32: m16 * b scales [block][token], as many sums of the 32 integers, then per tile
// of 8 tokens and block 512 bytes: signed high bytes of tokens 0-3, unsigned low ones, then the same of tokens 4-7. Tokens past
// m are zero. swiglu: a row has 2k values and channel c is silu(x[c]) * x[k + c]. Grid (m16, b).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r3.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r3.1<0;1,0>:ud    r1.4<0;1,0>:ud   {A@1}
(W)     add (1|M0)               r2.5<1>:d     r1.4<0;1,0>:d     15:w               {$0.dst}
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     shr (1|M0)               r2.4<1>:ud    r1.5<0;1,0>:ud    5:w              
(W)     and (1|M0)               r2.6<1>:d     r2.5<0;1,0>:d     -16:w               {I@3}
(~f0.0) goto (8|M0)                          L808                  L808                
L192:
(W)     mul (1|M0)               acc0.0<1>:ud  r3.1<0;1,0>:ud    r1.12<0;1,0>:uw 
        shl (8|M0)               r6.0<1>:w     r4.0<1;1,0>:w     2:w               {I@5}
(W)     mach (1|M0)              r5.0<1>:ud    r3.1<0;1,0>:ud    r1.6<0;1,0>:ud  
        mov (8|M0)               r7.0<1>:d     r6.0<1;1,0>:uw                   {I@2}
(W)     shl (1|M0)               r2.7<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r6.4<1>:d     r3.6<0;1,0>:d     7:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     2:w               {Compacted,I@4}
(W)     add (1|M0)               r4.4<1>:d     r2.0<0;1,0>:d     r2.7<0;1,0>:d    {I@4}
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r1.7<0;1,0>:d     0:w              
        add3 (8|M0)              r8.0<1>:d     r4.4<0;0>:d       r6.4<0;0>:d       r8.0<1>:d        {I@2}
        send.ugm (8|M0)          r9       r8      null:0  a0.0        0x22403500           {ExBSO,A@1,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mov (8|M0)               r13.0<1>:f    r9.0<1;1,0>:f                    {Compacted,$1.dst}
        mov (8|M0)               r14.0<1>:f    r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f                   {Compacted}
(f1.1)  goto (8|M0)                          L808                  L872                
L416:
        add (8|M0)               acc0.0<1>:d   r1.5<0;1,0>:d     r7.0<1;1,0>:d   
(W)     mov (1|M0)               a0.0<1>:ud    r2.2<0;1,0>:d                    {A@1}
        shl (8|M0)               r29.0<1>:d    acc0.0<1;1,0>:d   2:w              
        mul (8|M0)               r17.0<1>:f    r13.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        add3 (8|M0)              r29.0<1>:d    r29.0<1;0>:d      r4.4<0;0>:d       r6.4<0>:d        {I@1}
        mul (8|M0)               r19.0<1>:f    r14.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        sync.nop                             null                             {Compacted,I@1}
        send.ugm (8|M0)          r30      r29     null:0  a0.0        0x22403500           {ExBSO,$2} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               r21.0<1>:f    r15.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        mul (8|M0)               r23.0<1>:f    r16.0<1;1,0>:f    -1.442695e+00:f               {F@4}
        math.exp (8|M0)          r18.0<1>:f    r17.0<1;1,0>:f                   {@4,$3}
        math.exp (8|M0)          r20.0<1>:f    r19.0<1;1,0>:f                   {@3,$4}
        add (8|M0)               r18.0<1>:f    r18.0<1;1,0>:f    1.0:f               {Compacted,$3.dst}
        math.exp (8|M0)          r22.0<1>:f    r21.0<1;1,0>:f                   {@3,$5}
        add (8|M0)               r20.0<1>:f    r20.0<1;1,0>:f    1.0:f               {Compacted,$4.dst}
        math.exp (8|M0)          r24.0<1>:f    r23.0<1;1,0>:f                   {@3,$6}
        add (8|M0)               r22.0<1>:f    r22.0<1;1,0>:f    1.0:f               {Compacted,$5.dst}
        add (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    1.0:f               {Compacted,$6.dst}
        math.inv (8|M0)          r18.0<1>:f    r18.0<1;1,0>:f                   {@4,$7}
        math.inv (8|M0)          r20.0<1>:f    r20.0<1;1,0>:f                   {@3,$8}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$7.dst}
        math.inv (8|M0)          r22.0<1>:f    r22.0<1;1,0>:f                   {@3,$9}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$8.dst}
        math.inv (8|M0)          r24.0<1>:f    r24.0<1;1,0>:f                   {@3,$10}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r13.0<1>:f    acc0.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r16.0<1>:f    acc3.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted}
        goto (8|M0)                          L808                  L872                
L808:
        join (8|M0)                          L872                                
L824:
        mov (8|M0)               r13.0<1>:ud   0x0:ud                              {F@4}
        mov (8|M0)               r14.0<1>:ud   0x0:ud                              {F@3}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
L872:
        join (8|M0)                          L888                                
L888:
        sel (8|M0)    (ge)f0.0   acc0.0<1>:f   (abs)r13.0<1;1,0>:f  (abs)r14.0<1;1,0>:f {Compacted,A@2}
        sel (8|M0)    (ge)f0.0   acc1.0<1>:f   (abs)r15.0<1;1,0>:f  (abs)r16.0<1;1,0>:f {Compacted,F@2}
(W)     mov (8|M0)               r36.0<1>:ud   0xFF800000:ud                             
        sel (8|M0)    (ge)f0.0   r36.0<1>:f    acc0.0<1;1,0>:f   acc1.0<1;1,0>:f  {I@1}
(W)     mov (1|M0)               r53.4<1>:ud   0x4F800000:ud                             
(W)     mov (4|M0)               r70.0<1>:ud   r36.4<1;1,0>:ud                  {F@1}
(W)     mov (1|M0)               r53.5<1>:ud   0x46FFFE00:ud                             
(W)     sel (4|M0)    (ge)f0.0   r37.0<1>:f    r36.0<1;1,0>:f    r70.0<1;1,0>:f   {I@2}
(W)     mov (8|M0)               r50.0<1>:d    0:w                              
(W)     mov (2|M0)               r71.0<1>:ud   r37.2<1;1,0>:ud                  {F@1}
        cmp (8|M0)    (eq)f0.0   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     sel (2|M0)    (ge)f0.0   r38.0<1>:f    r37.0<1;1,0>:f    r71.0<1;1,0>:f   {I@2}
(W)     sel (1|M0)    (ge)f0.0   r4.5<1>:f     r38.0<0;1,0>:f    r38.1<0;1,0>:f   {F@1}
(W)     and (1|M0)    (eq)f1.1   r4.6<1>:d     r4.5<0;1,0>:d     2139095040:d               {F@1}
(W)     cmp (1|M0)    (ge)f1.0   null<1>:ud    r4.6<0;1,0>:ud    0x64000000:ud              {I@1}
(W&f1.1) sel (1|M0)              r4.7<1>:f     r53.4<0;1,0>:f    1.0:f              
(W&~f1.0) sel (1|M0)             r5.1<1>:f     r4.7<0;1,0>:f     0x2F800000:f               {F@1}
(W)     and (1|M0)    (eq)f1.0   null<1>:d     r4.5<0;1,0>:d     8388607:d               {F@1}
(W)     mul (1|M0)               r5.2<1>:f     r4.5<0;1,0>:f     r5.1<0;1,0>:f   
(W)     math.inv (1|M0)          r5.3<1>:f     r5.2<0;1,0>:f                    {@1,$11}
(W&~f1.0) cmp (1|M0)  (eq)f1.0   null<1>:d     r4.6<0;1,0>:d     0:w              
(W)     mul (1|M0)               r5.4<1>:f     r5.3<0;1,0>:f     32767.0:f               {$11.dst}
(W)     mul (1|M0)               r5.5<1>:f     r5.4<0;1,0>:f     r5.1<0;1,0>:f    {F@1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W&f0.1) cmp (1|M0)   (eq)f0.1   null<1>:f     r53.5<0;1,0>:f    r4.5<0;1,0>:f    {I@1}
(W&~f0.1) sel (1|M0)             r5.6<1>:f     r5.5<0;1,0>:f     1.0:f               {F@2}
(W)     cmp (1|M0)    (gt)f0.1   null<1>:f     r4.5<0;1,0>:f     0.0:f              
(W&f0.1) sel (1|M0)              r5.7<1>:f     r5.6<0;1,0>:f     0.0:f               {F@2}
        mul (8|M0)               acc0.0<1>:f   r13.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   r14.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   r16.0<1;1,0>:f    r5.7<0;1,0>:f    {Compacted}
        rnde (8|M0)              r43.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r45.0<1>:f    acc1.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r47.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rnde (8|M0)              r49.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r44.0<1>:d    r43.0<1;1,0>:f                   {Compacted,F@4}
        mov (8|M0)               r46.0<1>:d    r45.0<1;1,0>:f                   {Compacted,F@3}
        mov (8|M0)               r48.0<1>:d    r47.0<1;1,0>:f                   {Compacted,F@2}
        mov (8|M0)               r54.0<1>:d    r49.0<1;1,0>:f                   {Compacted,F@1}
        add (8|M0)               acc0.0<1>:d   r44.0<1;1,0>:d    r46.0<1;1,0>:d   {I@3}
        add3 (8|M0)              r50.0<1>:d    acc0.0<1;0>:d     r48.0<1;0>:d      r54.0<1>:d       {I@2}
(W)     add (4|M0)               r37.4<1>:d    r50.0<1;1,0>:d    r50.4<1;1,0>:d   {I@1}
(W)     add (2|M0)               r6.6<1>:d     r37.4<1;1,0>:d    r37.6<1;1,0>:d   {I@1}
(W)     add (1|M0)               r6.5<1>:d     r6.6<0;1,0>:d     r6.7<0;1,0>:d    {I@1}
(~f0.0) goto (8|M0)                          L1736                  L1736                
L1504:
(W)     add (1|M0)               r38.4<1>:d    r2.4<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r3.6<0;1,0>:d     r2.12<0;1,0>:uw  {Compacted}
(W)     mach (1|M0)              r51.0<1>:d    r3.6<0;1,0>:d     r2.6<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r38.4<0;1,0>:d    r2.12<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r56.0<1>:d    r38.4<0;1,0>:d    r2.6<0;1,0>:d   
(W)     add (1|M0)               r38.2<1>:d    r51.0<0;1,0>:d    r3.1<0;1,0>:d    {I@3}
(W)     add (1|M0)               r38.5<1>:d    r56.0<0;1,0>:d    r3.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r38.3<1>:d    r38.2<0;1,0>:d    2:w               {I@3}
(W)     shl (1|M0)               r38.6<1>:d    r38.5<0;1,0>:d    2:w               {I@3}
(W)     mul (1|M0)               r55.0<1>:f    r4.5<0;1,0>:f     3.051851e-05:f              
(W)     mov (1|M0)               r58.0<1>:f    r6.5<0;1,0>:d                    {Compacted}
(W)     add (1|M0)               r53.0<1>:ud   r38.3<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
(W)     add (1|M0)               r57.0<1>:ud   r38.6<0;1,0>:d    r2.1<0;1,0>:d    {I@2}
(W)     send.ugm (1|M0)          null     r53     r55:1   a0.0        0x22008504           {ExBSO,A@2,$12} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r57     r58:1   a0.0        0x22008504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32x1t.a32.bss[a0.0]
L1736:
        join (8|M0)                          L1752                                
L1752:
(W)     shl (1|M0)               r38.7<1>:d    r2.6<0;1,0>:d     1:w              
(W)     shr (1|M0)               r51.2<1>:ud   r3.1<0;1,0>:ud    3:w              
(W)     mul (1|M0)               acc0.0<1>:ud  r38.7<0;1,0>:ud   r2.8<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r59.0<1>:ud   r38.7<0;1,0>:ud   r2.4<0;1,0>:ud  
(W)     mul (1|M0)               acc0.0<1>:ud  r2.4<0;1,0>:ud    r51.4<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r61.0<1>:ud   r2.4<0;1,0>:ud    r51.2<0;1,0>:ud  {AccWrEn}
(W)     shl (1|M0)               r53.2<1>:d    r3.1<0;1,0>:d     5:w               {$12.src}
(W)     mov (1|M0)               r60.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        shr (8|M0)               r64.0<1>:ud   r48.0<1;1,0>:ud   8:w              
(W)     add (1|M0)               r51.4<1>:d    r60.0<0;1,0>:d    r3.6<0;1,0>:d    {I@2}
        shr (8|M0)               r65.0<1>:ud   r54.0<1;1,0>:ud   8:w              
(W)     shl (1|M0)               r53.1<1>:d    r59.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r51.6<1>:d    r51.4<0;1,0>:d    9:w               {I@3}
        shr (8|M0)               r62.0<1>:ud   r44.0<1;1,0>:ud   8:w              
        shr (8|M0)               r63.0<1>:ud   r46.0<1;1,0>:ud   8:w              
(W)     mov (1|M0)               a0.0<1>:ud    r2.3<0;1,0>:d                    {A@1}
        mov (8|M0)               r74.0<4>:b    r48.0<1;1,0>:d                  
        mov (8|M0)               r75.0<4>:b    r54.0<1;1,0>:d                  
// tokens 0-3 of a tile of 8 at 32 bytes each, tokens 4-7 from 256 on; the low bytes follow 128 bytes behind
(W)     and (1|M0) r53.3<1>:d r53.2<0;1,0>:d 96:w {A@1}
(W)     shl (1|M0) r53.4<1>:d r3.1<0;1,0>:d 6:w
(W)     and (1|M0) r53.4<1>:d r53.4<0;1,0>:d 256:w {I@1}
(W)     add (1|M0) r53.3<1>:d r53.3<0;1,0>:d r53.4<0;1,0>:d {I@1}
        sync.nop null {A@1}
        mov (8|M0)               r72.0<4>:b    r64.0<1;1,0>:d                  
        mov (8|M0)               r73.0<4>:b    r65.0<1;1,0>:d                   {I@7}
(W)     add (1|M0)               r51.5<1>:d    r2.1<0;1,0>:d     r53.1<0;1,0>:d   {I@7}
(W)     add3 (1|M0)              r51.7<1>:d    r2.1<0;0>:d       r53.1<0;0>:d      r51.6<0>:d       {I@7}
        mov (8|M0)               r68.0<4>:b    r44.0<1;1,0>:d                  
(W)     mov (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r66.0<4>:b    r62.0<1;1,0>:d                   {I@7}
(W)     add3 (1|M0)              r67.0<1>:d    r51.5<0;0>:d      r51.6<0;0>:d      r53.3<0>:d       {I@4}
(W)     add3 (1|M0)              r69.0<1>:d    r51.7<0;0>:d      r53.3<0;0>:d      128:w               {I@4}
        mov (8|M0)               r68.1<4>:b    r46.0<1;1,0>:d                  
        mov (8|M0)               r66.1<4>:b    r63.0<1;1,0>:d                  
        mov (8|M0)               r68.2<4>:b    r74.0<4;1,0>:b                  
        mov (8|M0)               r66.2<4>:b    r72.0<4;1,0>:b                  
        mov (8|M0)               r68.3<4>:b    r75.0<4;1,0>:b                  
        mov (8|M0)               r66.3<4>:b    r73.0<4;1,0>:b                  
(W)     shr (1|M0)               r51.1<1>:ud   r2.6<0;1,0>:ud    31:w              
(W)     send.ugm (1|M0)          null     r67     r66:1   a0.0        0x2200B704           {ExBSO,A@2,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          null     r69     r68:1   a0.0        0x2200B704           {ExBSO,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(W)     mov (1|M0)               r51.3<1>:d    r61.0<0;1,0>:d                  
        sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
L2360:
(W)     mov (16|M0)              null<1>:ud    0xFD3855FB:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4A8DFA66:ud                             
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
