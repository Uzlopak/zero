// Variant stateless: the shipped attn_qsa_nvfp4.cl compiled with -cl-intel-greater-than-4GB-buffer-required (64-bit stateless addressing, was stateful 32-bit); not hand-edited.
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
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.6<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r10.0<1>:d    r2.6<0;1,0>:d     r5.3<0;1,0>:d   
(W)     mov (1|M0)               r123.2<1>:d   r5.0<0;1,0>:d                   
(W)     shl (1|M0)               r5.7<1>:d     r10.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     mov (1|M0)               r123.1<1>:f   r5.1<0;1,0>:f                    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.12<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r122.0<1>:d   r5.7<0;1,0>:d     r5.6<0;1,0>:d   
(W)     mul (1|M0)               acc0.0<1>:d   r2.6<0;1,0>:d     r5.4<0;1,0>:uw  
(W)     mov (1|M0)               r122.5<1>:d   r122.0<0;1,0>:d                  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r2.6<0;1,0>:d     r5.2<0;1,0>:d   
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r5.6<0;1,0>:d     0:w              
(W)     mov (1|M0)               r122.6<1>:d   r122.0<0;1,0>:d                  {I@2}
(W)     mov (1|M0)               r123.3<1>:d   r2.1<0;1,0>:d                   
(W)     shl (1|M0)               r5.0<1>:d     r122.6<0;1,0>:d   2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r122.6<0;1,0>:ud  30:w               {F@1}
(W)     addc (1|M0)              r123.0<1>:ud  r5.0<0;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0)               r122.3<1>:d   r2.7<0;1,0>:d                   
(W)     mov (1|M0)               r5.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r122.0<2>:f   r123.0<0;1,0>:f                  {Compacted,I@3}
(W)     add3 (1|M0)              r122.1<2>:ud  r5.0<0;0>:ud      r5.1<0;0>:ud      r123.1<0>:ud     {I@1}
(W)     send.ugm (1|M0)          r123     r122    null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r123.5<1>:d   r123.0<0;1,0>:d   63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r5.0<1>:ud    r123.5<0;1,0>:ud  6:w               {I@1}
(~f1.1) goto (8|M0)                          L672                  L672                
L640:
(W)     mov (1|M0)               r122.2<1>:d   -1:w                              
        goto (8|M0)                          L672                  L1080                
L672:
        join (8|M0)                          L1080                                
L688:
(W)     add (1|M0)               r123.4<1>:d   r5.0<0;1,0>:d     r5.6<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r10.1<1>:d    r5.0<0;0>:d       r5.6<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.6<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r5.2<1>:f     r10.1<0;1,0>:ud                  {I@2}
(W)     mov (1|M0)               r5.0<1>:ud    r5.7<0;1,0>:f                    {F@2}
(W)     math.inv (1|M0)          r122.4<1>:f   r5.7<0;1,0>:f                    {$4}
(W)     add (1|M0)               r122.0<1>:d   r5.6<0;1,0>:d     -r5.0<0;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r5.0<1>:f     0xB4C00000:f                               {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r122.7<1>:f   r122.4<0;0>:f     r5.0<0;0>:f       r122.4<0>:f      {F@1}
(W)     mov (1|M0)               r5.0<1>:ud    r5.2<0;1,0>:f                    {F@1}
(W)     mul (1|M0)               r10.1<1>:f    r5.2<0;1,0>:f     r122.7<0;1,0>:f 
(W)     add3 (1|M0)              r122.1<1>:d   r123.4<0;0>:d     -r5.0<0;0>:d      -1:w               {I@1}
(W)     mov (1|M0)               r122.4<1>:ud  r10.1<0;1,0>:f                   {F@1}
(W)     mov (1|M0)               r5.0<1>:f     r122.0<0;1,0>:ud                 {Compacted,I@2}
(W)     mov (1|M0)               r5.1<1>:f     r122.1<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r122.0<1>:f   r122.4<0;1,0>:ud                 {Compacted,I@1}
(W)     mad (1|M0)               r5.2<1>:f     r5.2<0;0>:f       r122.0<0;0>:f     -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r5.0<1>:f     r5.1<0;0>:f       r122.0<0;0>:f     -r5.0<0>:f       {Compacted}
(W)     add (1|M0)               r5.0<1>:f     r5.2<0;1,0>:f     r5.0<0;1,0>:f    {Compacted,F@1}
(W)     mul (1|M0)               r5.0<1>:f     r122.7<0;1,0>:f   r5.0<0;1,0>:f    {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.1<1>:ud    r5.0<0;1,0>:f                    {A@1}
(W)     add (1|M0)               r5.0<1>:d     r5.1<0;1,0>:d     r122.4<0;1,0>:d  {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r5.0<1>:d     r5.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
(W)     add3 (1|M0)              r5.0<1>:d     r123.4<0;0>:d     -r5.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f0.0   r5.0<1>:ud    r5.0<0;1,0>:ud    r5.6<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r122.2<1>:d   r5.1<0;0>:d       r122.4<0;0>:d     -r5.0<0>:d       {I@1}
L1080:
        join (8|M0)                          L1096                                
L1096:
(W)     mul (1|M0)               acc0.0<1>:d   r122.3<0;1,0>:d   r122.4<0;1,0>:uw {I@2}
(W)     mach (1|M0)              r5.0<1>:d     r122.3<0;1,0>:d   r122.2<0;1,0>:d 
(W)     shr (1|M0)               r122.0<1>:ud  r123.5<0;1,0>:ud  6:w              
(W)     mov (1|M0)               r5.7<1>:d     r5.0<0;1,0>:d                    {I@2}
        mov (8|M0)               r50.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r10.1<1>:d    r5.7<0;1,0>:d     r122.2<0;1,0>:d  {I@2}
(W)     sel (1|M0)    (lt)f0.0   r122.7<1>:ud  r122.0<0;1,0>:ud  r10.1<0;1,0>:ud  {I@1}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.7<0;1,0>:ud    r122.7<0;1,0>:ud {I@1}
(f1.0)  goto (8|M0)                          L1496                  L1496                
L1240:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L1496                  L20528                
L1272:
(W)     shl (1|M0)               r123.4<1>:d   r123.3<0;1,0>:d   3:w              
        sync.nop                             null                             {Compacted,$1.dst}
        or (8|M0)                r3.0<1>:d     r123.4<0;1,0>:d   r50.0<1;1,0>:d   {Compacted,I@1}
(W)     mov (1|M0)               r123.4<1>:d   256:w                              
(W)     mul (8|M0)               acc0.0<1>:d   r3.0<1;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@2}
        mach (8|M0)              r3.0<1>:d     r3.0<1;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add3 (8|M0)              r3.0<1>:d     r122.5<0;0>:d     r3.0<1;0>:d       r122.3<0>:d      {I@1}
        mad (8|M0)               r6.0<1>:d     r123.8<0;0>:w     r3.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r8.1<2>:ud    r3.0<1;0>:ud      r6.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r8.0<2>:d     r7.0<1;1,0>:d                   
        mov (8|M0)               r6.0<1>:f     -inf:f                               {Compacted,I@2}
        mov (8|M0)               r7.0<1>:d     0:w                              
        send.ugm (8|M0)          null     r8      r6:2    0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1496                  L20528                
L1496:
        join (8|M0)                          L20528                                
L1512:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(~f0.0) goto (8|M0)                          L2808                  L2808                
L1544:
(W)     add (1|M0)               r123.5<1>:d   r10.0<0;1,0>:d    r123.3<0;1,0>:d 
        shl (8|M0)               r3.0<1>:w     r1.0<1;1,0>:w     3:w               {$1.dst}
        sync.nop                             null                             {Compacted,$5.src}
(W)     shl (1|M0)               r9.4<1>:d     r123.5<0;1,0>:d   9:w               {I@2}
        and (8|M0)               r9.0<1>:w     r3.0<1;1,0>:w     56:w               {I@2}
        shr (8|M0)               r3.0<1>:ud    r50.0<1;1,0>:ud   3:w              
        or (8|M0)                r6.0<1>:d     r9.4<0;1,0>:d     r50.0<1;1,0>:d   {Compacted,I@3}
        and (8|M0)               r8.0<1>:d     r3.0<1;1,0>:d     7:w               {Compacted,I@2}
(W)     mov (1|M0)               r9.4<1>:d     r4.0<0;1,0>:d                   
        shl (8|M0)               r3.0<1>:d     r6.0<1;1,0>:d     4:w               {Compacted,I@3}
(W)     mov (1|M0)               r9.5<1>:d     r4.1<0;1,0>:d                   
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r9.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:ud    28:w              
        mov (8|M0)               r3.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x180:uw             
        add3 (8|M0)              r10.1<2>:ud   r3.0<1;0>:ud      r6.0<1;0>:ud      r9.5<0>:ud       {I@2}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        and (8|M0)               r3.0<1>:d     r50.0<1;1,0>:d    448:w               {Compacted}
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@2,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r7.0<1>:d     r9.0<1;1,0>:uw                  
        bfn.0xFE (8|M0)          r3.0<1>:ud    r3.0<1;0>:ud      r7.0<1;0>:ud      r8.0<1>:ud       {I@1} // s0|s1|s2
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r12:4   0x0            0x02003504           {A@1,$6} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.1) goto (8|M0)                          L2552                  L2552                
L1864:
        add (8|M0)               r6.0<1>:d     r50.0<1;1,0>:d    128:w               {Compacted}
(W)     shl (1|M0)               r123.4<1>:d   r123.5<0;1,0>:d   9:w              
        cmp (8|M0)    (lt)f1.0   null<1>:uw    r1.0<1;1,0>:uw    0x100:uw             
        sync.nop                             null                             {Compacted,$6.src}
        or (8|M0)                r3.0<1>:d     r6.0<1;1,0>:d     r123.4<0;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r123.4<1>:d   r4.0<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    28:w              
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r123.4<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r123.4<1>:d   r4.1<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     448:w               {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r123.4<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r12.0<1;1,0>:d                  
        bfn.0xFE (8|M0)          r3.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r8.0<1>:ud       {I@3} // s0|s1|s2
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@2,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r12:4   0x0            0x02003504           {A@1,$7} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f1.0) goto (8|M0)                          L2552                  L2552                
L2104:
        add (8|M0)               r6.0<1>:d     r50.0<1;1,0>:d    256:w               {Compacted}
(W)     shl (1|M0)               r123.4<1>:d   r123.5<0;1,0>:d   9:w              
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x80:uw             
        sync.nop                             null                             {Compacted,$7.src}
        or (8|M0)                r3.0<1>:d     r6.0<1;1,0>:d     r123.4<0;1,0>:d  {Compacted,I@2}
(W)     mov (1|M0)               r123.4<1>:d   r4.0<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    28:w              
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r123.4<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r123.4<1>:d   r4.1<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     448:w               {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r123.4<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r12.0<1;1,0>:d                  
        bfn.0xFE (8|M0)          r3.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r8.0<1>:ud       {I@3} // s0|s1|s2
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@2,$8} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r12:4   0x0            0x02003504           {A@1,$8} // wr:1+4, rd:0; store.slm.d32x4.a32
(~f0.1) goto (8|M0)                          L2552                  L2552                
L2344:
        add (8|M0)               r6.0<1>:d     r50.0<1;1,0>:d    384:w               {Compacted}
(W)     shl (1|M0)               r123.4<1>:d   r123.5<0;1,0>:d   9:w              
        sync.nop                             null                             {Compacted,$8.src}
        or (8|M0)                r3.0<1>:d     r6.0<1;1,0>:d     r123.4<0;1,0>:d  {Compacted,I@1}
(W)     mov (1|M0)               r123.4<1>:d   r4.0<0;1,0>:d                   
        shl (8|M0)               r9.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    28:w              
        addc (8|M0)              r12.0<1>:ud   r9.0<1;1,0>:ud    r123.4<0;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     mov (1|M0)               r123.4<1>:d   r4.1<0;1,0>:d                   
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     448:w               {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r9.0<1;0>:ud      r3.0<1;0>:ud      r123.4<0>:ud     {I@2}
        mov (8|M0)               r10.0<2>:d    r12.0<1;1,0>:d                  
        bfn.0xFE (8|M0)          r3.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r8.0<1>:ud       {I@3} // s0|s1|s2
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@2,$9} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     4:w               {Compacted,I@1}
        send.slm (8|M0)          null     r3      r12:4   0x0            0x02003504           {A@1,$9} // wr:1+4, rd:0; store.slm.d32x4.a32
L2552:
        join (8|M0)                          L2808                                
L2568:
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L2808                  L2808                
L2600:
        shl (8|M0)               r6.0<1>:w     r1.0<1;1,0>:w     2:w              
        sync.allrd                           ($6,$7,$8,$9)                
        or (8|M0)                r3.0<1>:w     r6.0<1;1,0>:w     10240:w               {I@1}
        mov (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:uw                   {I@1}
        mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,I@1}
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
        or (8|M0)                r3.0<1>:w     r6.0<1;1,0>:w     10272:w               {$10.src}
        or (8|M0)                r6.0<1>:w     r6.0<1;1,0>:w     10304:w              
        mov (8|M0)               r7.0<1>:ud    r3.0<1;1,0>:uw                   {I@2}
        mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted,I@1}
        mov (8|M0)               r6.0<1>:ud    r6.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r7      r3:1    0x0            0x02000504           {$11} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r3.0<1>:f     1.0:f                               {Compacted,$11.src}
        send.slm (8|M0)          null     r6      r3:1    0x0            0x02000504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32.a32
L2808:
        join (8|M0)                          L20528                                
L2824:
(W)     mul (1|M0)               r5.0<1>:d     r5.3<0;1,0>:d     144:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.dst}
        sync.allrd                           ($6,$7,$8,$9,$12)                
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r3.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@1,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (8|M0)               r6.0<1>:w     0x76543210:v                               {$5.src}
(W)     mov (1|M0)               r122.4<1>:d   r2.8<0;1,0>:ub                  
        mov (8|M0)               r119.0<1>:d   r6.0<1;1,0>:uw                   {I@2}
        shl (8|M0)               r8.0<1>:w     r6.0<1;1,0>:w     4:w              
        shl (8|M0)               r7.0<1>:d     r119.0<1;1,0>:d   1:w               {Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r6.0<1;1,0>:w     0:w              
        addc (8|M0)              r117.0<1>:ud  r7.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r119.0<1;1,0>:ud  31:w              
(W)     mov (1|M0)               r7.0<1>:hf    0.0:hf                              {I@2}
        shl (8|M0)               r121.0<1>:d   r50.0<1;1,0>:d    2:w               {Compacted}
        shl (8|M0)               r3.0<1>:d     r119.0<1;1,0>:d   4:w               {Compacted,$14.src}
        add3 (8|M0)              r52.0<1>:ud   acc0.0<1;0>:ud    r7.0<0;0>:uw      r6.0<1>:ud       {A@1}
        shr (8|M0)               r6.0<1>:ud    r50.0<1;1,0>:ud   3:w              
        mov (8|M0)               r118.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mul (1|M0)               r5.2<1>:d     r123.3<0;1,0>:d   144:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:uw    r2.8<0;1,0>:ub    0x8:uw             
(W)     mov (1|M0)               r122.2<1>:d   r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r122.1<1>:d   r4.5<0;1,0>:d                   
(W)     mov (1|M0)               r122.0<1>:d   r4.6<0;1,0>:d                   
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
(W)     shl (1|M0)               r5.1<1>:d     r122.4<0;1,0>:d   2:w              
        mov (8|M0)               r116.0<1>:d   r8.0<1;1,0>:uw                  
        add (8|M0)               r121.0<1>:d   r121.0<1;1,0>:d   10336:w              
        add (8|M0)               r115.0<1>:d   r3.0<1;1,0>:d     256:w               {Compacted}
        add (8|M0)               r114.0<1>:d   r3.0<1;1,0>:d     1280:w               {Compacted}
        add (8|M0)               r113.0<1>:d   r3.0<1;1,0>:d     2304:w              
        add (8|M0)               r112.0<1>:d   r3.0<1;1,0>:d     3328:w              
        add (8|M0)               r111.0<1>:d   r3.0<1;1,0>:d     4352:w              
        add (8|M0)               r110.0<1>:d   r3.0<1;1,0>:d     5376:w              
        add (8|M0)               r109.0<1>:d   r3.0<1;1,0>:d     6400:w              
        add (8|M0)               r108.0<1>:d   r3.0<1;1,0>:d     7424:w              
        add (8|M0)               r107.0<1>:d   r3.0<1;1,0>:d     384:w               {Compacted}
        add (8|M0)               r106.0<1>:d   r3.0<1;1,0>:d     1408:w               {Compacted}
        add (8|M0)               r105.0<1>:d   r3.0<1;1,0>:d     2432:w              
        add (8|M0)               r104.0<1>:d   r3.0<1;1,0>:d     3456:w              
        add (8|M0)               r103.0<1>:d   r3.0<1;1,0>:d     4480:w              
        add (8|M0)               r102.0<1>:d   r3.0<1;1,0>:d     5504:w              
        add (8|M0)               r101.0<1>:d   r3.0<1;1,0>:d     6528:w              
        add (8|M0)               r100.0<1>:d   r3.0<1;1,0>:d     7552:w              
        add (8|M0)               r99.0<1>:d    r3.0<1;1,0>:d     512:w               {Compacted}
        add (8|M0)               r98.0<1>:d    r3.0<1;1,0>:d     1536:w               {Compacted}
        add (8|M0)               r86.0<1>:d    r3.0<1;1,0>:d     2560:w              
        add (8|M0)               r85.0<1>:d    r3.0<1;1,0>:d     3584:w              
        add (8|M0)               r84.0<1>:d    r3.0<1;1,0>:d     4608:w              
        add (8|M0)               r83.0<1>:d    r3.0<1;1,0>:d     5632:w              
        add (8|M0)               r82.0<1>:d    r3.0<1;1,0>:d     6656:w              
        add (8|M0)               r81.0<1>:d    r3.0<1;1,0>:d     7680:w              
        add (8|M0)               r80.0<1>:d    r3.0<1;1,0>:d     640:w               {Compacted}
        add (8|M0)               r79.0<1>:d    r3.0<1;1,0>:d     1664:w               {Compacted}
        add (8|M0)               r78.0<1>:d    r3.0<1;1,0>:d     2688:w              
        add (8|M0)               r77.0<1>:d    r3.0<1;1,0>:d     3712:w              
        add (8|M0)               r76.0<1>:d    r3.0<1;1,0>:d     4736:w              
        add (8|M0)               r75.0<1>:d    r3.0<1;1,0>:d     5760:w              
        add (8|M0)               r74.0<1>:d    r3.0<1;1,0>:d     6784:w              
        add (8|M0)               r73.0<1>:d    r3.0<1;1,0>:d     7808:w              
        add (8|M0)               r72.0<1>:d    r3.0<1;1,0>:d     768:w               {Compacted}
        add (8|M0)               r71.0<1>:d    r3.0<1;1,0>:d     1792:w               {Compacted}
        add (8|M0)               r70.0<1>:d    r3.0<1;1,0>:d     2816:w              
        add (8|M0)               r69.0<1>:d    r3.0<1;1,0>:d     3840:w              
        add (8|M0)               r68.0<1>:d    r3.0<1;1,0>:d     4864:w              
        add (8|M0)               r67.0<1>:d    r3.0<1;1,0>:d     5888:w              
        add (8|M0)               r66.0<1>:d    r3.0<1;1,0>:d     6912:w              
        add (8|M0)               r65.0<1>:d    r3.0<1;1,0>:d     7936:w              
        add (8|M0)               r64.0<1>:d    r3.0<1;1,0>:d     896:w               {Compacted}
        add (8|M0)               r63.0<1>:d    r3.0<1;1,0>:d     1920:w               {Compacted}
        add (8|M0)               r62.0<1>:d    r3.0<1;1,0>:d     2944:w              
        add (8|M0)               r57.0<1>:d    r3.0<1;1,0>:d     3968:w              
        add (8|M0)               r56.0<1>:d    r3.0<1;1,0>:d     4992:w              
        add (8|M0)               r55.0<1>:d    r3.0<1;1,0>:d     6016:w              
        add (8|M0)               r54.0<1>:d    r3.0<1;1,0>:d     7040:w              
        add (8|M0)               r53.0<1>:d    r3.0<1;1,0>:d     8064:w              
        add (8|M0)               r51.0<1>:d    r6.0<1;1,0>:d     128:w               {Compacted}
(W)     mov (1|M0)               r4.6<1>:d     r4.7<0;1,0>:d                   
L4088:
(W)     shl (1|M0)               r123.4<1>:d   r5.7<0;1,0>:d     6:w              
(W)     add (1|M0)               r4.7<1>:d     r123.0<0;1,0>:d   -r123.4<0;1,0>:d {I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.1<1>:ud    r4.7<0;1,0>:ud    0x40:uw              {I@1}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.1<0;1,0>:ud    r50.0<1;1,0>:ud  {I@1}
(~f1.1) goto (8|M0)                          L4312                  L4312                
L4168:
        add (8|M0)               acc0.0<1>:d   r122.6<0;1,0>:d   r50.0<1;1,0>:d  
        add3 (8|M0)              r9.0<1>:d     r123.4<0;0>:d     acc0.0<1;0>:d     1:w              
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r10.0<1>:ud   r6.0<1;1,0>:ud    r123.2<0;1,0>:ud {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r6.1<2>:ud    r8.0<1;0>:ud      r9.0<1;0>:ud      r123.1<0>:ud     {I@1}
        mov (8|M0)               r6.0<2>:d     r10.0<1;1,0>:d                  
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100580           {A@1,$0} // wr:2+0, rd:1; load.ugm.d32.a64
        send.slm (8|M0)          null     r121    r8:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
L4312:
        join (8|M0)                          L16856                                
L4328:
        sync.nop                             null                             {Compacted,$15.src}
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210001F           {$1} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r4.1<0;1,0>:ud    r122.4<0;1,0>:ud
(W)     mov (1|M0)               r4.0<1>:f     -7.052966e-38:f                               {Compacted}
(~f1.1) goto (8|M0)                          L14456                  L14456                
L4464:
(W)     mov (1|M0)               r4.5<1>:f     7.052966e-38:f                               {Compacted}
(W)     mov (1|M0)               r4.4<1>:d     r122.4<0;1,0>:d                 
L4488:
(W)     shl (1|M0)               r123.4<1>:d   r4.4<0;1,0>:d     2:w               {I@1}
        send.slm (8|M0)          r91      r3      null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.allrd                           ($2,$3)                
(W)     add (1|M0)               r6.0<1>:d     r123.4<0;1,0>:d   10336:w               {I@1}
        add (8|M0)               r120.0<1>:d   r3.0<1;1,0>:d     7168:w              
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$5.dst}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r123.4<1>:d   r5.2<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
(W)     addc (1|M0)              r12.0<1>:ud   r122.2<0;1,0>:ud  r123.4<0;1,0>:ud {AccWrEn,I@1}
(W)     shl (1|M0)               r123.4<1>:d   r4.4<0;1,0>:d     5:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r116.0<1;1,0>:ud {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r12.1<1>:ud   r6.0<0;1,0>:ud    r122.1<0;1,0>:ud {I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r13.0<1>:ud   r12.0<0;1,0>:ud   r117.0<1;1,0>:ud {AccWrEn,Compacted}
        add (8|M0)               r10.1<2>:ud   r6.0<1;1,0>:ud    r12.1<0;1,0>:ud  {I@2}
        mov (8|M0)               r10.0<2>:d    r7.0<1;1,0>:d                   
        sync.nop                             null                             {Compacted,$0.src}
        send.ugm (8|M0)          r6       r10     null:0  0x0            0x04403580           {A@1,$6} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r12.1<0;0>:ud     r52.0<1>:ud     
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r10.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r10.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (8|M0)          r14      r10     null:0  0x0            0x04100B80           {A@1,$7} // wr:2+0, rd:1; load.ugm.d16u32.a64
        and (8|M0)               r11.0<1>:d    r14.0<2;1,0>:uw   255:w               {$7.dst}
        shr (8|M0)               r13.0<1>:ud   r14.0<2;1,0>:uw   8:w              
        shl (8|M0)               r12.0<1>:d    r11.0<1;1,0>:d    20:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.0<1;1,0>:ud   0x7:uw             
        mov (8|M0)               r10.0<1>:f    r11.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r11.0<1;1,0>:d    127:w              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1006632960:d               {I@3}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
(f1.0)  mov (8|M0)               r10.0<1>:ud   r12.0<1;1,0>:ud                  {A@1}
        shl (8|M0)               r12.0<1>:d    r13.0<1;1,0>:d    20:w               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r14.0<2;1,0>:uw   0x7FF:uw             
(~f1.1) sel (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@3}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1006632960:d               {I@2}
        mov (8|M0)               r10.0<1>:f    r13.0<1;1,0>:ud                  {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r13.0<1;1,0>:d    127:w               {F@2}
        mul (8|M0)               r10.0<1>:f    r10.0<1;1,0>:f    1.953125e-03:f               {Compacted,F@1}
(f1.0)  mov (8|M0)               r10.0<1>:ud   r12.0<1;1,0>:ud                  {A@1}
        and (8|M0)               acc2.0<1>:d   r6.0<1;1,0>:d     15:w               {Compacted,$6.dst}
(~f1.1) sel (8|M0)               acc1.0<1>:f   r10.0<1;1,0>:f    qnan(0x3FFFFF):f               {I@2}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r16.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    4:w               {F@1}
        mul (8|M0)               r90.0<1>:f    r16.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    8:w               {F@1}
        mul (8|M0)               r89.0<1>:f    r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    12:w               {F@1}
        mul (8|M0)               r88.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        mul (8|M0)               r87.0<1>:f    r12.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r15.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    20:w               {F@1}
        mul (8|M0)               r61.0<1>:f    r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               acc2.0<1>:d   r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   28:w              
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r14.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    24:w               {F@1}
        mul (8|M0)               r60.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r12.0<1>:ud   r6.0<1;1,0>:ud    6:w               {F@1}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     -2147483648:d              
        mul (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       {I@1} // s0&s1|s2
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        mul (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@1}
        and (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,F@1}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r15.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:ud    4:w               {F@1}
        mul (8|M0)               r33.0<1>:f    r15.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r14.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:ud    8:w               {F@1}
        mul (8|M0)               r32.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r13.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:ud    12:w               {F@1}
        mul (8|M0)               r31.0<1>:f    r13.0<1;1,0>:f    acc0.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        mul (8|M0)               r30.0<1>:f    r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@1}
        shr (8|M0)               r6.0<1>:ud    r7.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r12.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r12.0<1>:ud   r7.0<1;1,0>:ud    20:w              
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted,I@1}
        mul (8|M0)               r29.0<1>:f    r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@1}
        shl (8|M0)               r13.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     15:w               {Compacted,F@1}
        bfn.0xE0 (8|M0)          r12.0<1>:ud   r13.0<1;0>:ud     r12.0<1;0>:ud     r4.0<0>:ud       {I@2} // (s0|s1)&s2
        shr (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:ud    24:w              
        mul (8|M0)               r12.0<1>:f    r12.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@2}
        shl (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    22:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r28.0<1>:f    r12.0<1;1,0>:f    acc0.0<1;1,0>:f  {F@1}
        bfn.0xE0 (8|M0)          r13.0<1>:ud   r14.0<1;0>:ud     r13.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r14.0<1>:f    r13.0<1;1,0>:f    8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r13.0<1>:ud   r7.0<1;1,0>:ud    6:w               {F@1}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     -2147483648:d              
        mul (8|M0)               r27.0<1>:f    r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r13.0<1;0>:ud     r4.5<0;0>:ud      r7.0<1>:ud       {I@1} // s0&s1|s2
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,F@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r7.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    4:w               {F@1}
        mul (8|M0)               r25.0<1>:f    r12.0<1;1,0>:f    acc1.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r7.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    8:w               {F@1}
        mul (8|M0)               r24.0<1>:f    r11.0<1;1,0>:f    acc1.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r7.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    12:w               {F@1}
        mul (8|M0)               r23.0<1>:f    r7.0<1;1,0>:f     acc1.0<1;1,0>:f 
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r13.0<1>:d    r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r13.0<1;0>:ud     r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r13.0<1>:ud   r8.0<1;1,0>:ud    6:w              
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        mul (8|M0)               r22.0<1>:f    r6.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        shr (8|M0)               r6.0<1>:ud    r8.0<1;1,0>:ud    16:w               {F@1}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     15:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r7.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    20:w              
        mul (8|M0)               r12.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@1}
        mul (8|M0)               r21.0<1>:f    r12.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        shr (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:ud    12:w               {F@1}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@2} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r8.0<1;1,0>:ud    24:w              
        mul (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        mul (8|M0)               r20.0<1>:f    r11.0<1;1,0>:f    acc1.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    15:w               {Compacted}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     -2147483648:d               {F@1}
        mul (8|M0)               r19.0<1>:f    r7.0<1;1,0>:f     acc1.0<1;1,0>:f 
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r13.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       {I@1} // s0&s1|s2
        and (8|M0)               r7.0<1>:d     r9.0<1;1,0>:d     15:w               {Compacted,F@1}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        mul (8|M0)               r18.0<1>:f    r6.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud    4:w              
        mul (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@1}
        mul (8|M0)               r17.0<1>:f    r11.0<1;1,0>:f    acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    24:w               {F@1}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@2} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud    8:w              
        mul (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@1}
        mul (8|M0)               r16.0<1>:f    r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r12.0<1;1,0>:d    22:w               {Compacted,F@1}
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r15.0<1>:f    r7.0<1;1,0>:f     acc1.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r12.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud    16:w               {F@1}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@1}
        mul (8|M0)               r14.0<1>:f    r6.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,A@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud    20:w              
        mul (8|M0)               r8.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     15:w               {Compacted,I@1}
        mul (8|M0)               r13.0<1>:f    r8.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r11.0<1;1,0>:d    22:w               {Compacted,F@1}
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r12.0<1>:f    r7.0<1;1,0>:f     acc1.0<1;1,0>:f 
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r11.0<1;0>:ud     r4.0<0>:ud       {I@1} // (s0|s1)&s2
        shr (8|M0)               r11.0<1>:ud   r9.0<1;1,0>:ud    6:w              
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     -2147483648:d              
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r11.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {I@1} // s0&s1|s2
        mul (8|M0)               r11.0<1>:f    r6.0<1;1,0>:f     acc1.0<1;1,0>:f  {A@1}
        mul (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     8.507059e+37:f               {Compacted}
        mul (8|M0)               acc1.0<1>:f   r9.0<1;1,0>:f     acc1.0<1;1,0>:f  {F@1}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r93.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r92.0<1>:f       {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r91.0<1>:f       {Compacted,F@1}
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     1024:w               {Compacted,F@1}
        add (8|M0)               r97.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r124     r91     null:0  0x0            0x02403500           {$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     2048:w               {$8.src}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r126.0<1>:f      {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r125.0<1>:f      {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r124.0<1>:f      {Compacted,F@1}
        add (8|M0)               r96.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@1}
        send.slm (8|M0)          r6       r91     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     3072:w               {$9.src}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$9.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r8.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r6.0<1>:f        {Compacted,F@1}
        add (8|M0)               r95.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@1}
        send.slm (8|M0)          r6       r91     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     4096:w               {$10.src}
        send.slm (8|M0)          r124     r91     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     5120:w               {$11.src}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$10.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r8.0<1>:f        {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$11.dst}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r7.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r126.0<1>:f      {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r6.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r125.0<1>:f      {Compacted,F@2}
        add (8|M0)               r94.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r124.0<1>:f      {Compacted,F@2}
        send.slm (8|M0)          r124     r120    null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r93.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted}
        send.slm (8|M0)          r6       r91     null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r91.0<1>:d    r3.0<1;1,0>:d     6144:w               {$13.src}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$13.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r8.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r6.0<1>:f        {Compacted,F@1}
        add (8|M0)               r92.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@1}
        send.slm (8|M0)          r6       r91     null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$14.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r8.0<1>:f        {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     r87.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r7.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r88.0<1;0>:f      r126.0<1>:f      {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r6.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r89.0<1;0>:f      r125.0<1>:f      {Compacted,F@2}
        add (8|M0)               r88.0<1>:d    r3.0<1;1,0>:d     128:w               {Compacted}
        add (8|M0)               r91.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r90.0<1;0>:f      r124.0<1>:f      {Compacted,F@2}
        add (8|M0)               r89.0<1>:d    r3.0<1;1,0>:d     1152:w               {Compacted}
        add (8|M0)               r87.0<1>:f    r6.0<1;1,0>:f     0.0:f               {Compacted,F@1}
        send.slm (8|M0)          r6       r88     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r90.0<1>:d    r3.0<1;1,0>:d     2176:w              
        send.slm (8|M0)          r124     r90     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$1.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r8.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r6.0<1>:f        {Compacted,F@1}
        add (8|M0)               r88.0<1>:f    r97.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
        send.slm (8|M0)          r6       r89     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$5.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r8.0<1>:f        {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted,$4.dst}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r7.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r126.0<1>:f      {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r6.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r125.0<1>:f      {Compacted,F@2}
        add (8|M0)               r89.0<1>:f    r96.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r124.0<1>:f      {Compacted,F@2}
        add (8|M0)               r90.0<1>:f    r95.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r95.0<1>:d    r3.0<1;1,0>:d     3200:w               {F@1}
        send.slm (8|M0)          r6       r95     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r95.0<1>:d    r3.0<1;1,0>:d     4224:w               {$6.src}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$6.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r8.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r6.0<1>:f        {Compacted,F@1}
        add (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
        send.slm (8|M0)          r6       r95     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r95.0<1>:d    r3.0<1;1,0>:d     5248:w               {$7.src}
        send.slm (8|M0)          r124     r95     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r95.0<1>:d    r3.0<1;1,0>:d     6272:w               {$8.src}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$7.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r8.0<1>:f        {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted,$8.dst}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r7.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r126.0<1>:f      {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r6.0<1>:f        {Compacted,F@2}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r125.0<1>:f      {Compacted,F@2}
        add (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@2}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r124.0<1>:f      {Compacted,F@2}
        send.slm (8|M0)          r124     r115    null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted}
        send.slm (8|M0)          r6       r95     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r95.0<1>:d    r3.0<1;1,0>:d     7296:w               {$10.src}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$10.dst}
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       acc3.0<1;0>:f     r8.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r7.0<1>:f     r8.0<1;0>:f       r60.0<1;0>:f      r7.0<1>:f        {Compacted,F@1}
        mad (8|M0)               r6.0<1>:f     r7.0<1;0>:f       r61.0<1;0>:f      r6.0<1>:f        {Compacted,F@1}
        add (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r6.0<1;1,0>:f    {Compacted,F@1}
        send.slm (8|M0)          r6       r95     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc3.0<1;0>:f     r8.0<1>:f       
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r126.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r61.0<1;0>:f      r6.0<1>:f       
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r125.0<1>:f     
        add (8|M0)               r58.0<1>:f    r87.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r124.0<1>:f     
        send.slm (8|M0)          r124     r110    null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r59.0<1>:f    r88.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r6       r114    null:0  0x0            0x02403500           {$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$13.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r6.0<1>:f       
        add (8|M0)               r60.0<1>:f    r89.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r6       r113    null:0  0x0            0x02403500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r6.0<1>:f       
        add (8|M0)               r61.0<1>:f    r90.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r87      r112    null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r87.0<1>:f      
        add (8|M0)               r87.0<1>:f    r94.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r94      r111    null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r97.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r96.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r30.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r95.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r31.0<1;0>:f      r126.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r94.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r32.0<1;0>:f      r125.0<1>:f     
        add (8|M0)               r88.0<1>:f    r93.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r124.0<1>:f     
        send.slm (8|M0)          r124     r107    null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r89.0<1>:f    r92.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r6       r109    null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$6.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r6.0<1>:f       
        add (8|M0)               r90.0<1>:f    r91.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r91      r108    null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r31.0<1;0>:f      r93.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted,$5.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r32.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.0<1;0>:f      r126.0<1>:f     
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r125.0<1>:f     
        add (8|M0)               r30.0<1>:f    r58.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r124.0<1>:f     
        send.slm (8|M0)          r91      r105    null:0  0x0            0x02403500           {A@4,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r31.0<1>:f    r59.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r6       r106    null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r124     r103    null:0  0x0            0x02403500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.0<1;0>:f      r8.0<1>:f       
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r93.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r6.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r92.0<1>:f      
        add (8|M0)               r32.0<1>:f    r60.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r91.0<1>:f      
        send.slm (8|M0)          r91      r102    null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r33.0<1>:f    r61.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r58      r104    null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   acc0.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r27.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r126.0<1>:f     
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r94.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r125.0<1>:f     
        mad (8|M0)               r8.0<1>:f     r9.0<1;0>:f       r27.0<1;0>:f      r93.0<1>:f       {Compacted,F@3}
        add (8|M0)               r58.0<1>:f    r87.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r124.0<1>:f     
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r28.0<1;0>:f      r92.0<1>:f       {Compacted,F@3}
        add (8|M0)               r59.0<1>:f    r88.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r91.0<1>:f      
        send.slm (8|M0)          r91      r98     null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r60.0<1>:f    r89.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r6       r101    null:0  0x0            0x02403500           {$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r124     r82     null:0  0x0            0x02403500           {$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,$14.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r27.0<1;0>:f      r8.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r7.0<1>:f       
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r6.0<1>:f       
        add (8|M0)               r61.0<1>:f    r90.0<1;1,0>:f    acc2.0<1;1,0>:f 
        send.slm (8|M0)          r87      r100    null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r27.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r29.0<1;0>:f      r87.0<1>:f      
        send.slm (8|M0)          r87      r86     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r26.0<1>:f    r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          r27      r99     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r29.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r93.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r89.0<1>:f      
        add (8|M0)               r27.0<1>:f    r31.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r88.0<1>:f      
        add (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f      
        send.slm (8|M0)          r91      r84     null:0  0x0            0x02403500           {A@4,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r29.0<1>:f    r33.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          r30      r85     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r87      r83     null:0  0x0            0x02403500           {$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$8.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r32.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r22.0<1;1,0>:f    r94.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r23.0<1;0>:f      r93.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r92.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r23.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               r9.0<1>:f     r22.0<1;1,0>:f    r127.0<1;1,0>:f  {Compacted,$1.dst}
        add (8|M0)               r30.0<1>:f    r58.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r23.0<1;0>:f      r126.0<1>:f      {Compacted,F@4}
        add (8|M0)               r31.0<1>:f    r59.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r125.0<1>:f     
        add (8|M0)               r32.0<1>:f    r60.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r124.0<1>:f     
        send.slm (8|M0)          r87      r79     null:0  0x0            0x02403500           {A@4,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r33.0<1>:f    r61.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r58      r81     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r22.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r23.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r78     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r22.0<1>:f    r26.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r23      r80     null:0  0x0            0x02403500           {A@1,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r26.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r25.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r23.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r24.0<1>:f    r27.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r23.0<1>:f    r28.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r87      r76     null:0  0x0            0x02403500           {A@4,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r25.0<1>:f    r29.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          r26      r77     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r75     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r28.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r19.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r26.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r26.0<1>:f    r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r27.0<1>:f    r31.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r87      r73     null:0  0x0            0x02403500           {A@4,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r28.0<1>:f    r32.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r29      r74     null:0  0x0            0x02403500           {A@1,$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r58      r72     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r18.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r19.0<1;0>:f      r31.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    r90.0<1;1,0>:f   {Compacted,$5.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r19.0<1;0>:f      r89.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r21.0<1;0>:f      r29.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r29.0<1>:f    r33.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r30      r71     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r20.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r19.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r58.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r18.0<1>:f    r24.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r32.0<1>:f      
        send.slm (8|M0)          r58      r69     null:0  0x0            0x02403500           {A@4,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r31.0<1>:f      
        send.slm (8|M0)          r87      r64     null:0  0x0            0x02403500           {$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r30.0<1>:f      
        send.slm (8|M0)          r30      r68     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r20.0<1>:f    r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          r21      r70     null:0  0x0            0x02403500           {A@1,$12} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,$12.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r15.0<1;0>:f      r23.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r16.0<1;0>:f      r22.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r17.0<1;0>:f      r21.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r32.0<1>:f      
        add (8|M0)               r21.0<1>:f    r25.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r31.0<1>:f      
        add (8|M0)               r22.0<1>:f    r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r30.0<1>:f      
        send.slm (8|M0)          r58      r66     null:0  0x0            0x02403500           {A@4,$13} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r23.0<1>:f    r27.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r24      r67     null:0  0x0            0x02403500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r14.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,$14.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r26.0<1>:f      
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$13.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r16.0<1;0>:f      r25.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r60.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r17.0<1;0>:f      r24.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r24.0<1>:f    r28.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r63     null:0  0x0            0x02403500           {A@1,$1} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r25.0<1>:f    r29.0<1;1,0>:f    acc0.0<1;1,0>:f 
        send.slm (8|M0)          r28      r65     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   r14.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r15.0<1;0>:f      r30.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r90.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r16.0<1;0>:f      r29.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r89.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$1.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r17.0<1;0>:f      r28.0<1>:f      
        send.slm (8|M0)          r26      r62     null:0  0x0            0x02403500           {A@1,$5} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r12.0<1;0>:f      r88.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r60.0<1>:f      
        send.slm (8|M0)          r30      r57     null:0  0x0            0x02403500           {$6} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r87.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r14.0<1>:f    r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r56     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc0.0<1>:f   acc1.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$5.dst}
        add (8|M0)               r16.0<1>:f    r20.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r11.0<1;0>:f      r28.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$6.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r32.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r26.0<1>:f      
        send.slm (8|M0)          r26      r55     null:0  0x0            0x02403500           {A@1,$8} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r11.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r30.0<1>:f      
        send.slm (8|M0)          r30      r54     null:0  0x0            0x02403500           {A@1,$9} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r12.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r19.0<1>:f    r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r53     null:0  0x0            0x02403500           {A@1,$10} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r29.0<1;1,0>:f   {Compacted,$8.dst}
        add (8|M0)               r20.0<1>:f    r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r28.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r27.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r11.0<1;0>:f      r32.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$10.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r13.0<1;0>:f      r26.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r12.0<1;0>:f      r31.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r11.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r21.0<1>:f    r24.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r12.0<1;0>:f      r59.0<1>:f      
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                             
        add (8|M0)               r8.0<1>:f     r18.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,I@1}
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r13.0<1;0>:f      r58.0<1>:f      
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {F@3}
        add (8|M0)               r6.0<1>:f     r14.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13072                  L13072                
L13032:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8192:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13072:
        join (8|M0)                          L14456                                
L13088:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r8.0<1>:ud    r16.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13256                  L13256                
L13216:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8196:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$12} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13256:
        join (8|M0)                          L14456                                
L13272:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r8.0<1>:ud    r17.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13440                  L13440                
L13400:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8200:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$13} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13440:
        join (8|M0)                          L14456                                
L13456:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$13.src}
        mov (8|M0)               r8.0<1>:ud    r19.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13624                  L13624                
L13584:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8204:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$14} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13624:
        join (8|M0)                          L14456                                
L13640:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$14.src}
        mov (8|M0)               r8.0<1>:ud    r20.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13808                  L13808                
L13768:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8208:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13808:
        join (8|M0)                          L14456                                
L13824:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$1.src}
        mov (8|M0)               r8.0<1>:ud    r21.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L13992                  L13992                
L13952:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8212:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L13992:
        join (8|M0)                          L14456                                
L14008:
(W)     mov (8|M0)               r8.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r8.0<1>:ud    r22.0<1;1,0>:ud                 
(W)     mov (4|M0)               r7.0<1>:ud    r8.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r7.0<1>:f     r8.0<1;1,0>:f     r7.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r7.4<1>:f     r7.0<0;1,0>:f     r7.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r7.5<1>:f     r7.1<0;1,0>:f     r7.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r7.4<0;1,0>:f     r7.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L14176                  L14176                
L14136:
(W)     mul (1|M0)               r8.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r7.0<1>:d     r123.4<0;1,0>:d   8216:w              
(W)     send.slm (1|M0)          null     r7      r8:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14176:
        join (8|M0)                          L14456                                
L14192:
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:ud                  
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r123.5<1>:f   r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L14360                  L14360                
L14320:
(W)     mul (1|M0)               r7.0<1>:f     r123.5<0;1,0>:f   0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r6.0<1>:d     r123.4<0;1,0>:d   8220:w              
(W)     send.slm (1|M0)          null     r6      r7:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14360:
        join (8|M0)                          L14456                                
L14376:
(W)     add (1|M0)               r123.4<1>:d   r4.4<0;1,0>:d     16:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r123.4<0;1,0>:ud  r4.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L14456                  L14456                
L14424:
(W)     mov (1|M0)               r4.4<1>:d     r123.4<0;1,0>:d                 
(W)     jmpi                                 L4488                                
L14456:
        join (8|M0)                          L16856                                
L14472:
        sync.allrd                           ($2,$3)                
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L15664                  L15664                
L14592:
        cmp (8|M0)    (gt)f1.0   null<1>:ud    r4.7<0;1,0>:ud    r119.0<1;1,0>:ud
(f1.0)  goto (8|M0)                          L14648                  L14648                
L14624:
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
        goto (8|M0)                          L14648                  L14856                
L14648:
        join (8|M0)                          L14856                                
L14664:
        sync.allrd                           ($1,$4,$5,$11,$12,$13,$14)                
        mov (8|M0)               r8.0<1>:d     r119.0<1;1,0>:d                  {$0.src}
        mov (8|M0)               r9.0<1>:f     -inf:f                               {Compacted}
L14704:
        shl (8|M0)               r7.0<1>:d     r8.0<1;1,0>:d     5:w               {Compacted,I@1}
        or (8|M0)                acc0.0<1>:d   r7.0<1;1,0>:d     r5.1<0;1,0>:d    {I@1}
        add (8|M0)               r7.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        sync.nop                             null                             {Compacted,$7.src}
        send.slm (8|M0)          r6       r7      null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$8.dst}
        sel (8|M0)    (ge)f0.0   r9.0<1>:f     r9.0<1;1,0>:f     r6.0<1;1,0>:f    {Compacted,F@1}
        add (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     8:w               {Compacted,F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r6.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L14856                  L14856                
L14824:
        mov (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d                   
(W)     jmpi                                 L14704                                
L14856:
        join (8|M0)                          L15664                                
L14872:
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     10240:w               {$7.src}
        sync.allrd                           ($1,$4,$5,$12,$13,$14)                
(W)     mov (8|M0)               r7.0<1>:ud    0xFF800000:ud                              {$11.src}
        mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {Compacted,I@1}
(W)     send.slm (1|M0)          r11      r6      null:0  0x0            0x02108500           {$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {F@1}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
(W)     sel (2|M0)    (ge)f0.0   r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r4.4<1>:f     r6.0<0;1,0>:f     r6.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     sel (1|M0)    (ge)f0.0   r10.0<1>:f    r11.0<0;1,0>:f    r4.4<0;1,0>:f    {F@1}
(f1.0)  goto (8|M0)                          L15096                  L15096                
L15072:
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        goto (8|M0)                          L15096                  L15336                
L15096:
        join (8|M0)                          L15336                                
L15112:
        mov (8|M0)               r8.0<1>:d     r119.0<1;1,0>:d                  {$0.src}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
L15136:
        shl (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     5:w               {Compacted,I@1}
        or (8|M0)                acc0.0<1>:d   r6.0<1;1,0>:d     r5.1<0;1,0>:d    {I@1}
        add (8|M0)               r6.0<1>:d     acc0.0<1;1,0>:d   8192:w              
        send.slm (8|M0)          r7       r6      null:0  0x0            0x02100500           {A@1,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     -r10.0<0;1,0>:f  {Compacted,F@3}
        mul (8|M0)               r7.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {$6} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     8:w               {Compacted,$6.src}
        add (8|M0)               r9.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r6.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L15336                  L15336                
L15304:
        mov (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d                   
(W)     jmpi                                 L15136                                
L15336:
        join (8|M0)                          L15664                                
L15352:
(W)     mov (8|M0)               r7.0<1>:ud    0x0:ud                              {F@1}
        mov (8|M0)               r7.0<1>:ud    r9.0<1;1,0>:ud                  
(W)     mov (4|M0)               r6.0<1>:ud    r7.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r7.0<1;1,0>:f     r6.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r4.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r4.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r4.5<1>:f     r4.4<0;1,0>:f     r4.5<0;1,0>:f    {F@1}
(~f0.1) goto (8|M0)                          L15664                  L15664                
L15480:
(W)     add (1|M0)               r4.4<1>:f     r11.0<0;1,0>:f    -r10.0<0;1,0>:f  {Compacted}
(W)     add (1|M0)               r6.0<1>:d     r5.1<0;1,0>:d     10304:w              
(W)     mul (1|M0)               r4.4<1>:f     r4.4<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     add (1|M0)               r7.0<1>:d     r5.1<0;1,0>:d     10272:w              
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$0.src}
(W)     math.exp (1|M0)          r8.0<1>:f     r4.4<0;1,0>:f                    {$8}
(W)     send.slm (1|M0)          null     r6      r8:1    0x0            0x02008504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32x1t.a32
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r6       r7      null:0  0x0            0x02108500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r6.0<1>:f     r4.5<0;0>:f       r8.0<0;0>:f       r6.0<0>:f        {Compacted,$9.dst}
(W)     send.slm (1|M0)          null     r7      r6:1    0x0            0x02008504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32x1t.a32
(W)     or (1|M0)                r6.0<1>:d     r5.1<0;1,0>:d     10240:w               {$10.src}
(W)     send.slm (1|M0)          null     r6      r10:1   0x0            0x02008504           {A@1,$6} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15664:
        join (8|M0)                          L16856                                
L15680:
        sync.allrd                           ($6,$7)                
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r6.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r6.10<1>:ub   r2.11<0;1,0>:ub                 
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$12.src}
(W)     mov (1|M0)               r4.4<1>:d     0:w                              
        sync.allrd                           ($1,$4,$5,$11,$12,$14)                
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r34.0<1>:f    r34.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted,$13.dst}
        mul (8|M0)               r35.0<1>:f    r35.0<1;1,0>:f    r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r36.0<1>:f    r36.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r37.0<1>:f    r37.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r38.0<1>:f    r38.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r39.0<1>:f    r39.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r40.0<1>:f    r40.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r41.0<1>:f    r41.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r42.0<1>:f    r42.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r43.0<1>:f    r43.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r44.0<1>:f    r44.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r45.0<1>:f    r45.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r46.0<1>:f    r46.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r47.0<1>:f    r47.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r49.0<1>:f    r49.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
L15984:
(W)     shl (1|M0)               r4.5<1>:d     r4.4<0;1,0>:d     2:w               {I@1}
(W)     add (1|M0)               r6.0<1>:d     r4.5<0;1,0>:d     10336:w               {I@1}
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x02108500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.0<0;1,0>:uw   {Compacted,$8.dst}
(W)     mach (1|M0)              r6.0<1>:d     r7.0<0;1,0>:d     r5.0<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r4.5<1>:d     r5.2<0;1,0>:d     r6.0<0;1,0>:d    {I@1}
(W)     addc (1|M0)              r12.0<1>:ud   r122.0<0;1,0>:ud  r4.5<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r9.0<1>:ud    r12.0<0;1,0>:ud   r118.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r4.5<1>:ud    r6.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$0.src}
        add (8|M0)               r6.1<2>:ud    r8.0<1;1,0>:ud    r4.5<0;1,0>:ud   {I@1}
        mov (8|M0)               r6.0<2>:d     r9.0<1;1,0>:d                   
        addc (8|M0)              r9.0<1>:ud    r12.0<0;1,0>:ud   r51.0<1;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100980           {A@2,$9} // wr:2+0, rd:1; load.ugm.d8u32.a64
        mov (8|M0)               r7.0<1>:d     r8.0<4;1,0>:ub                   {$9.dst}
        shl (8|M0)               r8.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,I@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        shr (8|M0)               r7.0<1>:ud    r7.0<1;1,0>:ud    4:w              
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r8.0<1;0>:ud      r6.0<1;0>:ud      r4.0<0>:ud       {I@2} // (s0|s1)&s2
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,A@1}
        shl (8|M0)               r6.0<1>:d     r7.0<1;1,0>:d     22:w               {Compacted,F@1}
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xE0 (8|M0)          r6.0<1>:ud    r6.0<1;0>:ud      r7.0<1;0>:ud      r4.0<0>:ud       {I@1} // (s0|s1)&s2
        mul (8|M0)               acc1.0<1>:f   r6.0<1;1,0>:f     8.507059e+37:f               {Compacted,I@1}
        add (8|M0)               r6.1<2>:ud    r8.0<1;1,0>:ud    r4.5<0;1,0>:ud   {F@1}
        mov (8|M0)               r6.0<2>:d     r9.0<1;1,0>:d                   
(W)     shl (1|M0)               r4.5<1>:d     r4.4<0;1,0>:d     5:w              
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04100980           {A@2,$10} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     add (1|M0)               r4.4<1>:d     r4.4<0;1,0>:d     1:w              
        mov (8|M0)               r7.0<1>:d     r8.0<4;1,0>:ub                   {$10.dst}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r8.0<4;1,0>:ub    0x7:uw             
        cmp (8|M0)    (eq)f1.0   null<1>:w     r8.0<4;1,0>:b     127:w              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     20:w               {Compacted,I@3}
        mov (8|M0)               r6.0<1>:f     r8.0<4;1,0>:ub                   {Compacted}
        add (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     1006632960:d               {I@1}
        mul (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
(f1.1)  mov (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f                    {I@1}
(f1.0)  mov (8|M0)               r6.0<1>:f     qnan(0x3FFFFF):f                              
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r4.4<0;1,0>:ud    r4.1<0;1,0>:ud   {F@2}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
(W)     add (1|M0)               r6.0<1>:d     r4.5<0;1,0>:d     8192:w               {F@1}
(W)     send.slm (1|M0)          r10      r6      null:0  0x0            0x0210C500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      acc0.0<1;0>:f     r10.0<0>:f       {Compacted,$8.dst}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      acc1.0<1;0>:f     r10.0<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      acc0.0<1;0>:f     r10.1<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      acc1.0<1;0>:f     r10.1<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      acc0.0<1;0>:f     r10.2<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      acc1.0<1;0>:f     r10.2<0>:f       {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      acc0.0<1;0>:f     r10.3<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      acc1.0<1;0>:f     r10.3<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      acc0.0<1;0>:f     r10.4<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      acc1.0<1;0>:f     r10.4<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      acc0.0<1;0>:f     r10.5<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      acc1.0<1;0>:f     r10.5<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      acc0.0<1;0>:f     r10.6<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      acc1.0<1;0>:f     r10.6<0>:f       {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      acc0.0<1;0>:f     r10.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      acc1.0<1;0>:f     r10.7<0>:f       {Compacted}
(f1.1)  goto.b (8|M0)                        L16704                  L15984                
L16704:
        join (8|M0)                          L16856                                
L16720:
(W)     send.slm (1|M0)          r6       r2      null:0  0x0            0x0210001F           {$9} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r6.2<1>:f     0.0:f                               {Compacted,I@1}
(W)     mov (2|M0)               r6.10<1>:ub   r2.11<0;1,0>:ub                  {F@1}
(W)     send.gtwy (1|M0)         null     r6      null:0  0x0            0x02000004           {A@1,$15} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r5.7<1>:d     r5.7<0;1,0>:d     1:w              
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.7<0;1,0>:ud    r122.7<0;1,0>:ud {I@1}
(f1.0)  goto.b (8|M0)                        L16856                  L4088                
L16856:
        join (8|M0)                          L20528                                
L16872:
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r4.0<1>:d     r4.2<0;1,0>:d                   
        shl (8|M0)               r18.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted,I@2}
(W)     shl (1|M0)               r4.1<1>:d     r123.3<0;1,0>:d   3:w              
(W)     mov (1|M0)               r5.0<1>:d     r4.3<0;1,0>:d                   
        shr (8|M0)               r3.0<1>:ud    r3.0<1;1,0>:ud    29:w              
        addc (8|M0)              r18.0<1>:ud   r18.0<1;1,0>:ud   r4.0<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
        add3 (8|M0)              r3.0<1>:ud    acc0.0<1;0>:ud    r3.0<1;0>:ud      r5.0<0>:ud       {I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r122.0<1>:d   r4.1<0;1,0>:d     r5.6<0;1,0>:d   
        mov (8|M0)               r24.0<1>:f    r34.0<1;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
        mov (8|M0)               r25.0<1>:f    r35.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
        mov (8|M0)               r19.0<1>:f    r36.0<1;1,0>:f                   {Compacted}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        addc (8|M0)              r26.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r20.0<1>:f    r37.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r16.0<1>:f    r38.0<1;1,0>:f                   {Compacted}
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r22.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M0)               r17.0<1>:f    r39.0<1;1,0>:f                   {Compacted}
        send.ugm (8|M0)          null     r22     r24:2   0x0            0x04001584           {A@1,$10} // wr:2+2, rd:0; store.ugm.d32x2.a64
        mov (8|M0)               r14.0<1>:f    r40.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r15.0<1>:f    r41.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<1>:f    r42.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r13.0<1>:f    r43.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r10.0<1>:f    r44.0<1;1,0>:f                   {Compacted,$6.src}
        mov (8|M0)               r11.0<1>:f    r45.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($1,$4,$5,$11,$12,$13,$14)                
        mov (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f                   {Compacted,$0.src}
        mov (8|M0)               r9.0<1>:f     r47.0<1;1,0>:f                   {Compacted}
        sync.allrd                           ($3,$7,$15)                
        mov (8|M0)               r6.0<1>:f     r48.0<1;1,0>:f                   {Compacted,$2.src}
        mov (8|M0)               r7.0<1>:f     r49.0<1;1,0>:f                   {Compacted}
(~f0.1) goto (8|M0)                          L17536                  L17536                
L17336:
(W)     mov (1|M0)               r122.0<1>:ud  0x2820:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.slm (1|M0)          r23      r122    null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2800:uw                              {$8.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
(W)     send.slm (1|M0)          r21      r122    null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r22.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$9.src}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r21.1<1>:f    r23.0<0;1,0>:f                   {Compacted,$8.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r22.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r21:1   0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L17536:
        join (8|M0)                          L20528                                
L17552:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     1:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$11.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r24.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r22.1<2>:ud   r21.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r22.0<2>:d    r24.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r22     r19:2   0x0            0x04001584           {A@1,$12} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L17968                  L17968                
L17768:
(W)     mov (1|M0)               r122.0<1>:ud  0x2824:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r21      r122    null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2804:uw                              {$13.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r19      r122    null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r20.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r19.1<1>:f    r21.0<0;1,0>:f                   {Compacted,$13.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r20.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r19:1   0x0            0x02009584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L17968:
        join (8|M0)                          L20528                                
L17984:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     2:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$15.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r22.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r19.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r20.0<2>:d    r22.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r20     r16:2   0x0            0x04001584           {A@1,$0} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L18400                  L18400                
L18200:
(W)     mov (1|M0)               r122.0<1>:ud  0x2828:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r19      r122    null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2808:uw                              {$1.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r16      r122    null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r17.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r16.1<1>:f    r19.0<0;1,0>:f                   {Compacted,$1.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r17.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r16:1   0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L18400:
        join (8|M0)                          L20528                                
L18416:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     3:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$3.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r17.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r20.1<2>:ud   r16.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r20.0<2>:d    r17.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r20     r14:2   0x0            0x04001584           {A@1,$4} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L18832                  L18832                
L18632:
(W)     mov (1|M0)               r122.0<1>:ud  0x282C:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r16      r122    null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x280C:uw                              {$5.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r14      r122    null:0  0x0            0x02108500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r15.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$6.src}
        sync.nop                             null                             {Compacted,$6.dst}
(W)     mov (1|M0)               r14.1<1>:f    r16.0<0;1,0>:f                   {Compacted,$5.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r15.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r14:1   0x0            0x02009584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L18832:
        join (8|M0)                          L20528                                
L18848:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$7.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$4.src}
        addc (8|M0)              r15.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r16.1<2>:ud   r14.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r16.0<2>:d    r15.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r16     r12:2   0x0            0x04001584           {A@1,$8} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L19264                  L19264                
L19064:
(W)     mov (1|M0)               r122.0<1>:ud  0x2830:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r14      r122    null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2810:uw                              {$9.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$8.src}
(W)     send.slm (1|M0)          r12      r122    null:0  0x0            0x02108500           {A@2,$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r13.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$10.src}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     mov (1|M0)               r12.1<1>:f    r14.0<0;1,0>:f                   {Compacted,$9.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r13.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r12:1   0x0            0x02009584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19264:
        join (8|M0)                          L20528                                
L19280:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     5:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$11.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r13.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r14.1<2>:ud   r12.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r14.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r14     r10:2   0x0            0x04001584           {A@1,$12} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L19696                  L19696                
L19496:
(W)     mov (1|M0)               r122.0<1>:ud  0x2834:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r12      r122    null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2814:uw                              {$13.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$12.src}
(W)     send.slm (1|M0)          r10      r122    null:0  0x0            0x02108500           {A@2,$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r11.0<1>:ud   r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$14.src}
        sync.nop                             null                             {Compacted,$14.dst}
(W)     mov (1|M0)               r10.1<1>:f    r12.0<0;1,0>:f                   {Compacted,$13.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r11.0<0;1,0>:f                   {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r10:1   0x0            0x02009584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19696:
        join (8|M0)                          L20528                                
L19712:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     6:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.2<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.2<0;1,0>:d     r5.6<0;1,0>:d    {$15.src}
(W)     add3 (1|M0)              r4.2<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     258:w               {I@1}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.4<1>:ud    r4.2<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$12.src}
        addc (8|M0)              r11.0<1>:ud   r18.0<1;1,0>:ud   r4.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r12.1<2>:ud   r10.0<1;0>:ud     r3.0<1;0>:ud      r4.4<0>:ud       {I@1}
        mov (8|M0)               r12.0<2>:d    r11.0<1;1,0>:d                  
        send.ugm (8|M0)          null     r12     r8:2    0x0            0x04001584           {A@1,$0} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L20128                  L20128                
L19928:
(W)     mov (1|M0)               r122.0<1>:ud  0x2838:uw                             
(W)     add (1|M0)               r4.2<1>:d     r4.2<0;1,0>:d     256:w              
(W)     send.slm (1|M0)          r10      r122    null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r122.0<1>:ud  0x2818:uw                              {$1.src}
(W)     shl (1|M0)               r4.3<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
        sync.nop                             null                             {Compacted,$0.src}
(W)     send.slm (1|M0)          r8       r122    null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r9.0<1>:ud    r4.3<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r4.2<1>:ud    r4.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r122.0<1>:ud  acc0.0<0;1,0>:ud                 {Compacted,$2.src}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               r8.1<1>:f     r10.0<0;1,0>:f                   {Compacted,$1.dst}
(W)     add3 (1|M0)              r122.1<2>:ud  r122.0<0;0>:ud    r4.2<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r122.0<2>:f   r9.0<0;1,0>:f                    {Compacted,I@1}
(W)     send.ugm (1|M0)          null     r122    r8:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20128:
        join (8|M0)                          L20528                                
L20144:
(W)     add (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     7:w               {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r4.1<0;1,0>:d     r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r122.0<1>:d   r4.1<0;1,0>:d     r5.6<0;1,0>:d    {$3.src}
(W)     add3 (1|M0)              r4.1<1>:d     r122.0<0;0>:d     r122.3<0;0>:d     r122.5<0>:d      {I@1}
(W)     mul (1|M0)               r4.1<1>:d     r4.1<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     2:w               {I@1}
(W)     shr (1|M0)               r4.3<1>:ud    r4.1<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$0.src}
        addc (8|M0)              r9.0<1>:ud    r18.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r10.1<2>:ud   r8.0<1;0>:ud      r3.0<1;0>:ud      r4.3<0>:ud       {I@1}
        mov (8|M0)               r10.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (8|M0)          null     r10     r6:2    0x0            0x04001584           {A@1,$4} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L20528                  L20528                
L20344:
(W)     add (1|M0)               r4.2<1>:d     r4.1<0;1,0>:d     256:w              
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                             
(W)     shl (1|M0)               r3.1<1>:d     r4.2<0;1,0>:d     2:w               {I@2}
(W)     send.slm (1|M0)          r8       r3      null:0  0x0            0x02108500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r3.0<1>:ud    0x281C:uw                              {$5.src}
(W)     addc (1|M0)              r7.0<1>:ud    r3.1<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,$4.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x02108500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     shr (1|M0)               r3.1<1>:ud    r4.2<0;1,0>:ud    30:w               {$6.dst}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r6.0<2>:f     r7.0<0;1,0>:f                    {Compacted}
(W)     add3 (1|M0)              r6.1<2>:ud    r3.0<0;0>:ud      r3.1<0;0>:ud      r5.0<0>:ud       {I@1}
(W)     mov (1|M0)               r4.1<1>:f     r8.0<0;1,0>:f                    {Compacted,$5.dst}
(W)     send.ugm (1|M0)          null     r6      r4:1    0x0            0x02009584           {A@1,$7} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20528:
        join (8|M0)                          L20544                                
L20544:
(W)     mov (8|M0)               r112.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
(W)     send.gtwy (1|M0)         null     r112    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L20568:
(W)     mov (16|M0)              null<1>:ud    0xAB7485E:ud                             
(W)     mov (16|M0)              null<1>:ud    0xF30D25E3:ud                             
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
