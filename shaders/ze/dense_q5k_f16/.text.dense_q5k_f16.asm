L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r177.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r178.8<2>:b   r177.8<0;1,0>:b                  {A@1}
(W)     shl (1|M0)               r186.6<1>:d   r177.1<0;1,0>:d   6:w              
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     add (1|M0)               r6.0<1>:d     r2.0<0;1,0>:d     -1:w               {Compacted,$0.dst}
(W)     shr (1|M0)               r8.0<1>:ud    r2.1<0;1,0>:ud    1:w              
(W)     and (1|M0)               r2.12<2>:b    r178.8<0;1,0>:b   7:w               {I@5}
(W)     mov (1|M0)               r186.5<1>:d   r178.8<0;1,0>:ub                
        mov (8|M0)               r40.0<1>:d    r4.0<1;1,0>:w                    {I@5}
(W)     shl (1|M0)               r246.4<1>:d   r177.6<0;1,0>:d   7:w              
(W)     mov (1|M0)               r178.0<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r3.0<1>:d     r2.12<0;1,0>:ub                  {I@4}
(W)     shr (1|M0)               r2.4<1>:ud    r186.5<0;1,0>:ud  3:w               {I@4}
(W)     shl (1|M0)               r2.3<1>:d     r186.5<0;1,0>:d   3:w              
(W)     shl (1|M0)               r186.2<1>:d   r186.5<0;1,0>:d   9:w              
(W)     shr (1|M0)               r186.4<1>:ud  r2.1<0;1,0>:ud    5:w              
(W)     shl (1|M0)               r3.1<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r2.4<0;1,0>:d     0:w               {I@5}
        add (8|M0)               r215.0<1>:d   r2.3<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@5}
(W)     shl (1|M0)               r186.7<1>:d   r3.0<0;1,0>:d     10:w               {Compacted}
(W)     shl (1|M0)               r178.1<1>:d   r2.4<0;1,0>:d     9:w              
(W)     or (1|M0)                r3.2<1>:d     r3.1<0;1,0>:d     r186.6<0;1,0>:d  {I@5}
        add (8|M0)               r214.0<1>:d   r3.1<0;1,0>:d     r40.0<1;1,0>:d   {Compacted}
        shl (8|M0)               r215.0<1>:d   r215.0<1;1,0>:d   2:w               {Compacted,I@5}
(W)     shl (1|M0)               r3.0<1>:d     r2.4<0;1,0>:d     8:w               {Compacted}
(W&f0.1) sel (1|M0)              r2.5<1>:d     r1.0<0;1,0>:d     r1.2<0;1,0>:d   
        add (8|M0)               r5.0<1>:d     r3.2<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@5}
(W&f0.1) sel (1|M0)              r2.6<1>:d     r1.1<0;1,0>:d     r1.3<0;1,0>:d   
        shl (8|M0)               r214.0<1>:d   r214.0<1;1,0>:d   2:w               {Compacted,I@6}
(W)     add (1|M0)               r246.3<1>:d   r3.0<0;1,0>:d     268452864:d               {I@5}
        sel (8|M0)    (lt)f0.0   r7.0<1>:ud    r5.0<1;1,0>:ud    r6.0<0;1,0>:ud   {Compacted,I@4}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    r8.0<0;1,0>:uw   {I@1}
        mach (8|M0)              r10.0<1>:ud   r7.0<1;1,0>:ud    r8.0<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r9.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r13.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r11.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r12.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r41.0<1>:ud   r11.0<1;1,0>:ud   r2.5<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r12.0<1;1,0>:d   {Compacted,I@2}
(W)     shr (1|M0)               r2.5<1>:ud    r2.1<0;1,0>:ud    8:w              
(W)     mov (1|M0)               r3.2<2>:d     r41.0<0;1,0>:d                   {I@3}
        add3 (8|M0)              r42.0<1>:ud   acc0.0<1;0>:ud    r13.0<1;0>:ud     r2.6<0>:ud       {I@3}
(W)     mov (1|M0)               r7.0<2>:d     r41.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r41.2<0;1,0>:d                  
(W)     mov (1|M0)               r3.3<2>:d     r42.0<0;1,0>:d                   {I@3}
(W)     mov (1|M0)               r7.1<2>:f     r42.1<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r2.7<2>:d     r42.2<0;1,0>:d                  
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     mov (1|M0)               r3.3<2>:f     r42.3<0;1,0>:f                   {Compacted,I@1}
(W)     mov (1|M0)               r3.2<2>:d     r41.3<0;1,0>:d                  
(W)     mov (2|M0)               r8.0<1>:f     r7.0<1;1,0>:f                    {Compacted,F@2}
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                  
(W)     send.ugm (1|M0)          r5       r4      null:0  0x0            0x0220D580           {$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.7<2>:d     r42.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$1.src}
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {A@2}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r14      r8      null:0  0x0            0x0220D580           {$2} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@3,$3} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r3.3<2>:d     r42.6<0;1,0>:d                  
(W)     mov (1|M0)               r3.2<2>:d     r41.6<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x0220D580           {A@3,$4} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r2.6<2>:d     r41.5<0;1,0>:d                  
        sync.nop                             null                             {Compacted,$4.src}
(W)     mov (2|M0)               r4.0<1>:ud    r3.2<1;1,0>:ud                   {I@2}
(W)     and (1|M0)               r3.8<2>:b     r178.8<0;1,0>:b   -2:w              
        sync.nop                             null                             {Compacted,$3.src}
(W)     mov (2|M0)               r9.0<1>:ud    r2.6<1;1,0>:ud                   {I@3}
(W)     mov (1|M0)               r246.5<1>:d   r3.8<0;1,0>:ub                   {I@2}
        mov (8|M0)               r121.0<1>:f   r5.0<1;1,0>:f                    {Compacted,$1.dst}
(W)     mov (1|M0)               r5.1<2>:d     r42.4<0;1,0>:d                   {F@1}
(W)     mov (1|M0)               r5.0<2>:d     r41.4<0;1,0>:d                  
        mov (8|M0)               r113.0<1>:f   r6.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r123.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$3.dst}
        mov (8|M0)               r115.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r10      r9      null:0  0x0            0x0220D580           {A@1,$5} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r124.0<1>:f   r7.0<1;1,0>:f                    {Compacted,$4.dst}
        mov (8|M0)               r116.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
(W)     send.ugm (1|M0)          r7       r4      null:0  0x0            0x0220D580           {A@1,$6} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.1<2>:d     r42.7<0;1,0>:d                  
(W)     send.ugm (1|M0)          r12      r6      null:0  0x0            0x0220D580           {$7} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r5.0<2>:d     r41.7<0;1,0>:d                  
        add3 (8|M0)              r9.0<1>:d     r246.4<0;0>:d     r2.3<0;0>:d       r40.0<1>:d       {$5.src}
        mov (8|M0)               r122.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$2.dst}
        mov (8|M0)               r114.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r6.0<1>:f     r5.0<1;1,0>:f                    {Compacted,A@2}
        mul (8|M0)               acc0.0<1>:ud  r9.0<1;1,0>:ud    r2.10<0;1,0>:uw  {I@1}
        mov (8|M0)               r126.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$5.dst}
        mov (8|M0)               r118.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r119.0<1>:f   r8.0<1;1,0>:f                    {Compacted,$6.dst}
        mach (8|M0)              r8.0<1>:ud    r9.0<1;1,0>:ud    r2.5<0;1,0>:ud   {AccWrEn,Compacted,F@1}
        mov (8|M0)               r125.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$7.dst}
        mov (8|M0)               r117.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r12      r6      null:0  0x0            0x0220D580           {A@1,$8} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r127.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r7.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,F@1}
        sync.nop                             null                             {Compacted,$8.src}
        mul (8|M0)               r6.0<1>:d     r8.0<1;1,0>:d     0xB0:uw              {I@2}
(W)     shl (1|M0)               r2.5<1>:d     r186.5<0;1,0>:d   2:w              
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0xB0:uw              {I@3}
(W)     and (1|M0)               r186.3<1>:d   r2.5<0;1,0>:d     4:w               {I@2}
        mach (8|M0)              r5.0<1>:ud    r7.0<1;1,0>:ud    0xB0:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r246.6<1>:d   r186.3<0;1,0>:d   3:w               {I@2}
        mov (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r10.0<1>:d    r5.0<1;1,0>:d     r6.0<1;1,0>:d    {Compacted,I@3}
        addc (8|M0)              r169.0<1>:ud  r4.0<1;1,0>:ud    r1.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        add3 (8|M0)              r212.0<1>:ud  acc0.0<1;0>:ud    r10.0<1;0>:ud     r1.5<0>:ud       {I@2}
        addc (8|M0)              r9.0<1>:ud    r169.0<1;1,0>:ud  0x10:ud              {AccWrEn,Compacted,I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r4.0<1>:ud    r169.0<1;1,0>:ud  0x30:ud              {AccWrEn,Compacted}
        add (8|M0)               r14.1<2>:ud   r11.0<1;1,0>:ud   r212.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r14.0<2>:d    r9.0<1;1,0>:d                   
        mov (8|M0)               r5.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04804580           {A@2,$9} // wr:2+0, rd:8; load.ugm.d32x8.a64
        add (8|M0)               r6.1<2>:ud    r5.0<1;1,0>:ud    r212.0<1;1,0>:ud {Compacted,I@1}
        mov (8|M0)               r6.0<2>:d     r4.0<1;1,0>:d                   
        mov (8|M0)               r128.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$8.dst}
        mov (8|M0)               r120.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r12.0<2>:d    r169.0<1;1,0>:d                  {A@1}
        mov (8|M0)               r12.1<2>:d    r212.0<1;1,0>:d                 
        send.ugm (8|M0)          r36      r12     null:0  0x0            0x04403580           {A@1,$10} // wr:2+0, rd:4; load.ugm.d32x4.a64
        send.ugm (8|M0)          r8       r6      null:0  0x0            0x04804580           {$11} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r211.0<1>:f   r16.0<1;1,0>:f                   {Compacted,$9.dst}
        mov (8|M0)               r209.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r210.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r208.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r207.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r16.0<1>:d    r211.0<1;1,0>:d   4:w               {Compacted,F@5}
        shl (8|M0)               r5.0<1>:d     r209.0<1;1,0>:d   4:w               {Compacted,F@4}
        shl (8|M0)               r17.0<1>:d    r210.0<1;1,0>:d   4:w               {Compacted,F@3}
        mov (8|M0)               r206.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r4.0<1>:d     r208.0<1;1,0>:d   4:w               {Compacted,F@3}
        and (8|M0)               r16.0<1>:d    r16.0<1;1,0>:d    269488144:d               {I@4}
        sync.nop                             null                             {Compacted,$11.src}
        shl (8|M0)               r6.0<1>:d     r207.0<1;1,0>:d   4:w               {Compacted,F@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    269488144:d               {I@5}
        mov (8|M0)               r205.0<1>:f   r22.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r7.0<1>:d     r206.0<1;1,0>:d   4:w               {Compacted,F@2}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     269488144:d               {I@6}
        and (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     269488144:d               {I@5}
        mov (8|M0)               r204.0<1>:f   r23.0<1;1,0>:f                   {Compacted}
        shl (8|M0)               r18.0<1>:d    r205.0<1;1,0>:d   4:w               {Compacted,F@2}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@4}
        shl (8|M0)               r19.0<1>:d    r204.0<1;1,0>:d   4:w               {Compacted,F@1}
        and (8|M0)               r18.0<1>:d    r18.0<1;1,0>:d    269488144:d               {I@3}
        and (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    269488144:d               {I@2}
        mov (8|M0)               r217.0<1>:f   r37.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r203.0<1>:f   r8.0<1;1,0>:f                    {Compacted,$11.dst}
        mov (8|M0)               r175.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r176.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r174.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r173.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r203.0<1;0>:ud    r178.0<0;0>:ud    r16.0<1>:ud      {F@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r175.0<1;0>:ud    r178.0<0;0>:ud    r5.0<1>:ud       {A@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r8.0<1>:ud    r176.0<1;0>:ud    r178.0<0;0>:ud    r17.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r170.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r172.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r5.0<4>:ub    r16.3<4;1,0>:ub                  {I@3}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r174.0<1;0>:ud    r178.0<0;0>:ud    r4.0<1>:ud       {F@4} // s0&s1|s2
        bfn.0xF8 (8|M0)          r11.0<1>:ud   r173.0<1;0>:ud    r178.0<0;0>:ud    r6.0<1>:ud       {F@3} // s0&s1|s2
        mov (8|M0)               r15.0<4>:ub   r16.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r29.0<4>:ub   r16.2<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r8.1<4;1,0>:ub                   {I@6}
        mov (8|M0)               r4.0<2>:hf    r5.0<4;1,0>:ub                   {A@5}
        mov (8|M0)               r5.0<4>:ub    r9.1<4;1,0>:ub                   {F@1}
        mov (8|M0)               r171.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r172.0<1;0>:ud    r178.0<0;0>:ud    r7.0<1>:ud       // s0&s1|s2
        mov (8|M0)               r28.0<2>:hf   r15.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r21.0<2>:hf   r29.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r22.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r17.0<4>:ub   r8.2<4;1,0>:ub                  
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r15.0<4>:ub   r8.3<4;1,0>:ub                   {F@4}
        mov (8|M0)               r21.1<2>:uw   r4.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r6.0<4>:ub    r9.3<4;1,0>:ub                   {F@1}
        mov (8|M0)               r8.0<4>:ub    r10.1<4;1,0>:ub                 
        mov (8|M0)               r4.0<2>:hf    r5.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r20.0<2>:hf   r16.0<4;1,0>:ub                 
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r171.0<1;0>:ud    r178.0<0;0>:ud    r18.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r24.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r22.1<2>:uw   r7.0<2;1,0>:uw                  
        mov (8|M0)               r16.0<4>:ub   r9.2<4;1,0>:ub                   {F@2}
        mov (8|M0)               r18.0<2>:hf   r15.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r24.1<2>:uw   r4.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                  
        mov (8|M0)               r4.0<4>:ub    r10.3<4;1,0>:ub                 
        mov (8|M0)               r6.0<4>:ub    r11.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r8.0<4>:ub    r11.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r26.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r23.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r25.0<2>:hf   r16.0<4;1,0>:ub                  {I@5}
        mov (8|M0)               r26.1<2>:uw   r15.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r17.0<4>:ub   r10.2<4;1,0>:ub                  {F@2}
        mov (8|M0)               r25.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r9.0<4>:ub    r11.2<4;1,0>:ub                 
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r15.0<2>:hf   r8.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r4.0<4>:ub    r12.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r8.0<4>:ub    r13.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<4>:ub    r12.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r170.0<1;0>:ud    r178.0<0;0>:ud    r19.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r20.1<2>:uw   r28.0<2;1,0>:uw                 
        mov (8|M0)               r27.0<2>:hf   r17.0<4;1,0>:ub                 
        mov (8|M0)               r28.0<2>:hf   r11.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r10.0<4>:ub   r12.2<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r27.1<2>:uw   r5.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r28.1<2>:uw   r7.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                  
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {I@2}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r8.0<4>:ub    r14.3<4;1,0>:ub                  {F@3}
        mov (8|M0)               r4.0<4>:ub    r13.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r6.0<4>:ub    r14.1<4;1,0>:ub                  {F@1}
        mov (8|M0)               r30.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r32.0<2>:hf   r13.0<4;1,0>:ub                 
        mov (8|M0)               r31.0<2>:hf   r10.0<4;1,0>:ub                 
        mov (8|M0)               r30.1<2>:uw   r5.0<2;1,0>:uw                   {F@3}
        mov (8|M0)               r32.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r31.1<2>:uw   r7.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r10.0<4>:ub   r14.2<4;1,0>:ub                 
        mov (8|M0)               r5.0<2>:hf    r4.0<4;1,0>:ub                   {A@4}
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r7.0<2>:hf    r6.0<4;1,0>:ub                   {I@2}
        and (8|M0)               r4.0<1>:d     r217.0<1;1,0>:d   63:w               {Compacted,F@3}
        mov (8|M0)               r8.0<1>:uw    r36.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r11.0<4>:ub   r13.2<4;1,0>:ub                 
        mov (8|M0)               r34.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r10.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r34.1<2>:uw   r7.0<2;1,0>:uw                   {A@2}
        mov (8|M0)               r35.1<2>:uw   r9.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r216.0<1>:f   r38.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r7.0<1>:f     r4.0<1;1,0>:ud                   {Compacted,A@2}
        mov (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:hf                  
        mov (8|M0)               r33.0<2>:hf   r11.0<4;1,0>:ub                 
        mov (8|M0)               r33.1<2>:uw   r5.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r23.1<2>:uw   r18.0<2;1,0>:uw                 
(W)     or (1|M0)                r5.0<1>:d     r186.2<0;1,0>:d   268435456:d              
        mov (8|M0)               r29.1<2>:uw   r15.0<2;1,0>:uw                 
(W)     or (1|M0)                r6.0<1>:d     r186.2<0;1,0>:d   268435712:d              
        add (8|M0)               r10.0<1>:d    r215.0<1;1,0>:d   268451840:d              
        mov (8|M0)               r11.0<1>:uw   r36.1<2;1,0>:uw                 
        and (8|M0)               r43.0<1>:d    r216.0<1;1,0>:d   63:w               {Compacted}
        mul (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,I@7}
(W)     send.slm (1|M0)          null     r5      r20:8   0x0            0x0200E704           {A@6,$12} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     send.slm (1|M0)          null     r6      r28:8   0x0            0x0200E704           {A@4,$13} // wr:1+8, rd:0; store.slm.d64x32t.a32
        mov (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:hf                  {I@2}
        sync.nop                             null                             {Compacted,$12.src}
        mov (8|M0)               r5.0<1>:f     r43.0<1;1,0>:ud                  {Compacted,I@1}
        send.slm (8|M0)          null     r10     r9:1    0x0            0x02000504           {A@3,$14} // wr:1+1, rd:0; store.slm.d32.a32
(W)     mov (8|M0)               r9.0<1>:f     7.826805e-03:f                               {$14.src}
        add (8|M0)               r4.0<1>:d     r215.0<1;1,0>:d   268452352:d              
(W)     or (1|M0)                r6.0<1>:d     r186.7<0;1,0>:d   268443648:d               {$13.src}
        mul (8|M0)               r5.0<1>:f     -acc0.0<1;1,0>:f  r5.0<1;1,0>:f    {Compacted,F@2}
        mov (8|M0)               r10.0<1>:f    r9.0<0;1,0>:f                    {Compacted,F@2}
        mov (8|M0)               r11.0<1>:d    r9.1<0;1,0>:d                   
        mov (8|M0)               r12.0<1>:d    r9.2<0;1,0>:d                   
        mov (8|M0)               r13.0<1>:d    r9.3<0;1,0>:d                   
        mov (8|M0)               r14.0<1>:d    r9.4<0;1,0>:d                   
        mov (8|M0)               r15.0<1>:d    r9.5<0;1,0>:d                   
        mov (8|M0)               r16.0<1>:d    r9.6<0;1,0>:d                   
        mov (8|M0)               r17.0<1>:d    r9.7<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:f    r9.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r27.0<1>:d    r9.1<0;1,0>:d                   
        mov (8|M0)               r28.0<1>:d    r9.2<0;1,0>:d                   
        mov (8|M0)               r29.0<1>:d    r9.3<0;1,0>:d                   
        sync.nop                             null                             {Compacted,A@2}
        dpas.8x8 (8|M0)          r18:f         null:f            r10:hf            r121.0:hf        {$15}
        mov (8|M0)               r30.0<1>:d    r9.4<0;1,0>:d                   
        mov (8|M0)               r31.0<1>:d    r9.5<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:d    r9.6<0;1,0>:d                   
        mov (8|M0)               r33.0<1>:d    r9.7<0;1,0>:d                   
        send.slm (8|M0)          null     r4      r5:1    0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        mov (8|M0)               r4.0<1>:w     0x76543210:v                               {$0.src}
(W)     add (1|M0)               r2.3<1>:d     r6.0<0;1,0>:d     r178.1<0;1,0>:d 
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     1:w               {I@2}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     2:w              
(W)     mov (1|M0)               r7.0<1>:ud    r2.3<0;1,0>:ud                   {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r4.0<1;1,0>:w     6:w              
(W)     or (1|M0)                r8.0<1>:d     r2.3<0;1,0>:d     256:w               {Compacted}
(W)     send.slm (1|M0)          null     r7      r121:8  0x0            0x0200E704           {A@3,$1} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     mov (1|M0)               r246.14<1>:uw  f0.1<0;1,0>:uw                  {Compacted}
(W)     mov (1|M0)               r246.15<1>:uw  f1.1<0;1,0>:uw                 
(W)     send.slm (1|M0)          null     r8      r113:8  0x0            0x0200E704           {A@3,$2} // wr:1+8, rd:0; store.slm.d64x32t.a32
        sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r18:f         r18:f             r26:hf            r113.0:hf        {$15}
(f0.1)  sel (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    r18.0<1;1,0>:f   {$15.dst}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     3:w               {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    acc0.0<1;1,0>:f 
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     4:w               {F@1}
(W)     mov (1|M0)               r5.0<1>:f     0x10004400:f                              
(W)     mov (1|M0)               r247.0<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r7.0<1>:f     r21.0<1;1,0>:f    acc0.0<1;1,0>:f  {$1.src}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     5:w               {F@1}
        add3 (8|M0)              r6.0<1>:d     r3.0<0;0>:d       r214.0<1;0>:d     r5.0<0>:d       
(f1.1)  mov (8|M0)               r7.0<1>:f     r22.0<1;1,0>:f                  
(W)     mov (1|M0)               r247.1<1>:uw  f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r247.2<1>:uw  f0.1<0;1,0>:uw                  
(f0.1)  mov (8|M0)               r7.0<1>:f     r23.0<1;1,0>:f                  
        cmp (8|M0)    (eq)f0.1   null<1>:w     r4.0<1;1,0>:w     7:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:f     r24.0<1;1,0>:f                  
(f0.1)  mov (8|M0)               r7.0<1>:f     r25.0<1;1,0>:f                  
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$2.src}
(W)     send.slm (1|M0)          r8       r177    null:0  0x0            0x0210001F           {$4} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r9.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r9.10<1>:ub   r177.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r8.0<1;1,0>:ud                   {$4.dst}
(W)     send.gtwy (1|M0)         null     r9      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r186.4<0;1,0>:d   0:w              
(~f0.0) goto (8|M0)                          L5408                  L5408                
L4368:
        mov (8|M0)               r169.0<1>:d   0:w                              
        mov (8|M0)               r170.0<1>:d   0:w                              
        mov (8|M0)               r171.0<1>:d   0:w                              
        mov (8|M0)               r172.0<1>:d   0:w                              
        mov (8|M0)               r173.0<1>:d   0:w                              
        mov (8|M0)               r174.0<1>:d   0:w                              
        mov (8|M0)               r175.0<1>:d   0:w                              
        mov (8|M0)               r176.0<1>:d   0:w                              
        mov (8|M0)               r161.0<1>:d   0:w                              
        mov (8|M0)               r162.0<1>:d   0:w                              
        mov (8|M0)               r163.0<1>:d   0:w                              
        mov (8|M0)               r164.0<1>:d   0:w                              
        mov (8|M0)               r165.0<1>:d   0:w                              
        mov (8|M0)               r166.0<1>:d   0:w                              
        mov (8|M0)               r167.0<1>:d   0:w                              
        mov (8|M0)               r168.0<1>:d   0:w                              
        mov (8|M0)               r153.0<1>:d   0:w                              
        mov (8|M0)               r154.0<1>:d   0:w                              
        mov (8|M0)               r155.0<1>:d   0:w                              
        mov (8|M0)               r156.0<1>:d   0:w                              
        mov (8|M0)               r157.0<1>:d   0:w                              
        mov (8|M0)               r158.0<1>:d   0:w                              
        mov (8|M0)               r159.0<1>:d   0:w                              
        mov (8|M0)               r160.0<1>:d   0:w                              
        mov (8|M0)               r145.0<1>:d   0:w                              
        mov (8|M0)               r146.0<1>:d   0:w                              
        mov (8|M0)               r147.0<1>:d   0:w                              
        mov (8|M0)               r148.0<1>:d   0:w                              
        mov (8|M0)               r149.0<1>:d   0:w                              
        mov (8|M0)               r150.0<1>:d   0:w                              
        mov (8|M0)               r151.0<1>:d   0:w                              
        mov (8|M0)               r152.0<1>:d   0:w                              
        mov (8|M0)               r137.0<1>:d   0:w                              
        mov (8|M0)               r138.0<1>:d   0:w                              
        mov (8|M0)               r139.0<1>:d   0:w                              
        mov (8|M0)               r140.0<1>:d   0:w                              
        mov (8|M0)               r141.0<1>:d   0:w                              
        mov (8|M0)               r142.0<1>:d   0:w                              
        mov (8|M0)               r143.0<1>:d   0:w                              
        mov (8|M0)               r144.0<1>:d   0:w                              
        mov (8|M0)               r129.0<1>:d   0:w                              
        mov (8|M0)               r130.0<1>:d   0:w                              
        mov (8|M0)               r131.0<1>:d   0:w                              
        mov (8|M0)               r132.0<1>:d   0:w                              
        mov (8|M0)               r133.0<1>:d   0:w                              
        mov (8|M0)               r134.0<1>:d   0:w                              
        mov (8|M0)               r135.0<1>:d   0:w                              
        mov (8|M0)               r136.0<1>:d   0:w                              
        mov (8|M0)               r121.0<1>:d   0:w                              
        mov (8|M0)               r122.0<1>:d   0:w                              
        mov (8|M0)               r123.0<1>:d   0:w                              
        mov (8|M0)               r124.0<1>:d   0:w                              
        mov (8|M0)               r125.0<1>:d   0:w                              
        mov (8|M0)               r126.0<1>:d   0:w                              
        mov (8|M0)               r127.0<1>:d   0:w                              
        mov (8|M0)               r128.0<1>:d   0:w                              
        mov (8|M0)               r113.0<1>:d   0:w                              
        mov (8|M0)               r114.0<1>:d   0:w                              
        mov (8|M0)               r115.0<1>:d   0:w                              
        mov (8|M0)               r116.0<1>:d   0:w                              
        mov (8|M0)               r117.0<1>:d   0:w                              
        mov (8|M0)               r118.0<1>:d   0:w                              
        mov (8|M0)               r119.0<1>:d   0:w                              
        mov (8|M0)               r120.0<1>:d   0:w                              
        goto (8|M0)                          L5408                  L16704                
L5408:
        join (8|M0)                          L16704                                
L5424:
(W)     shl (1|M0)               r4.0<1>:d     r246.5<0;1,0>:d   3:w               {Compacted}
(W)     or (1|M0)                r6.0<2>:b     r178.8<0;1,0>:b   1:w               {$3.src}
        shl (8|M0)               r3.0<1>:d     r43.0<1;1,0>:d    8:w               {Compacted}
(W)     mov (1|M0)               r2.3<1>:d     63:w                              
(W)     or (1|M0)                r10.0<1>:d    r186.3<0;1,0>:d   1:w               {Compacted}
        add (8|M0)               r5.0<1>:d     r4.0<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@5}
(W)     or (1|M0)                r12.0<1>:d    r186.3<0;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r7.0<1>:d     r6.0<0;1,0>:ub                   {I@6}
(W)     or (1|M0)                r4.0<1>:d     r186.3<0;1,0>:d   3:w               {Compacted}
        bfn.0xEA (8|M0)          r243.0<1>:ud  r3.0<1;0>:ud      r217.0<1;0>:ud    r2.3<0>:ud       {I@6} // s0|s1&s2
(W)     shl (1|M0)               r10.1<1>:d    r10.0<0;1,0>:d    3:w               {Compacted,I@6}
(W)     shl (1|M0)               r2.3<1>:d     r12.0<0;1,0>:d    3:w               {Compacted,I@5}
(W)     shl (1|M0)               r7.1<1>:d     r7.0<0;1,0>:d     3:w               {Compacted,I@5}
(W)     shl (1|M0)               r4.1<1>:d     r4.0<0;1,0>:d     3:w               {Compacted,I@5}
        or (8|M0)                acc2.0<1>:d   r246.6<0;1,0>:d   r40.0<1;1,0>:d  
        addc (8|M0)              r242.0<1>:ud  r41.0<1;1,0>:ud   0x40:ud              {AccWrEn,Compacted}
        add (8|M0)               acc4.0<1>:d   r10.1<0;1,0>:d    r40.0<1;1,0>:d   {I@6}
        add (8|M0)               acc6.0<1>:d   r2.3<0;1,0>:d     r40.0<1;1,0>:d   {I@6}
        add (8|M0)               r8.0<1>:d     r7.1<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@6}
        add (8|M0)               r6.0<1>:d     r4.1<0;1,0>:d     r40.0<1;1,0>:d   {Compacted,I@6}
(W)     add (1|M0)               r246.0<1>:d   r186.7<0;1,0>:d   268443648:d              
        mov (8|M0)               r213.0<1>:d   r36.0<1;1,0>:d                  
        mov (8|M0)               r244.0<1>:d   r39.0<1;1,0>:d                  
(W)     shl (1|M0)               r246.2<1>:d   r246.5<0;1,0>:d   9:w              
(W)     shl (1|M0)               r186.1<1>:d   r186.3<0;1,0>:d   10:w              
(W)     mov (1|M0)               r178.3<1>:d   15:w                              
        mov (8|M0)               r194.0<1>:ud  0x0:ud                             
        mov (8|M0)               r185.0<1>:ud  0x0:ud                             
        mov (8|M0)               r184.0<1>:ud  0x0:ud                             
        mov (8|M0)               r183.0<1>:ud  0x0:ud                             
        mov (8|M0)               r182.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r181.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r180.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r179.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r202.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r193.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r192.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r191.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r190.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r189.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r188.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r187.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r136.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r201.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r200.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r199.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r198.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r197.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r196.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r195.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r144.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r135.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r134.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r133.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r132.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r131.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r130.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r129.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r152.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r143.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r142.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r141.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r140.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r139.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r138.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r137.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r160.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r151.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r150.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r149.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r148.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r147.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r146.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r145.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r168.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r159.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r158.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r157.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r156.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r155.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r154.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r153.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r234.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r167.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r166.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r165.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r164.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r163.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r162.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r161.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r178.5<1>:d   0:w                              
        mov (8|M0)               r233.0<1>:d   r170.0<1;1,0>:d                 
        mov (8|M0)               r232.0<1>:d   r171.0<1;1,0>:d                 
        mov (8|M0)               r231.0<1>:d   r172.0<1;1,0>:d                 
        mov (8|M0)               r230.0<1>:d   r173.0<1;1,0>:d                 
        mov (8|M0)               r229.0<1>:d   r174.0<1;1,0>:d                 
        mov (8|M0)               r228.0<1>:d   r175.0<1;1,0>:d                 
        mov (8|M0)               r227.0<1>:d   r176.0<1;1,0>:d                 
        mov (8|M0)               r226.0<1>:d   r203.0<1;1,0>:d                 
        mov (8|M0)               r245.0<1>:d   r204.0<1;1,0>:d                 
        mov (8|M0)               r218.0<1>:d   r205.0<1;1,0>:d                 
        mov (8|M0)               r219.0<1>:d   r206.0<1;1,0>:d                 
        mov (8|M0)               r220.0<1>:d   r207.0<1;1,0>:d                 
        mov (8|M0)               r221.0<1>:d   r208.0<1;1,0>:d                 
        mov (8|M0)               r222.0<1>:d   r209.0<1;1,0>:d                 
        mov (8|M0)               r223.0<1>:d   r210.0<1;1,0>:d                 
        mov (8|M0)               r224.0<1>:d   r211.0<1;1,0>:d                 
(W)     mov (1|M0)               r178.2<1>:d   1:w                              
(W)     shl (1|M0)               r186.0<1>:d   r10.0<0;1,0>:d    10:w               {Compacted}
        shl (8|M0)               r240.0<1>:d   r5.0<1;1,0>:d     2:w               {Compacted}
(W)     shl (1|M0)               r178.7<1>:d   r12.0<0;1,0>:d    10:w               {Compacted}
(W)     shl (1|M0)               r246.1<1>:d   r7.0<0;1,0>:d     9:w               {Compacted}
(W)     shl (1|M0)               r178.6<1>:d   r4.0<0;1,0>:d     10:w               {Compacted}
        shl (8|M0)               r238.0<1>:d   acc2.0<1;1,0>:d   2:w              
        add (8|M0)               r241.0<1>:ud  acc0.0<1;1,0>:ud  r42.0<1;1,0>:ud 
        shl (8|M0)               r237.0<1>:d   acc4.0<1;1,0>:d   2:w              
(W)     add (1|M0)               r186.7<1>:d   r186.7<0;1,0>:d   r178.1<0;1,0>:d 
        shl (8|M0)               r236.0<1>:d   acc6.0<1;1,0>:d   2:w              
        shl (8|M0)               r239.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r235.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
L6704:
(W)     add (1|M0)               r178.4<1>:d   r178.5<0;1,0>:d   1:w              
(W)     and (1|M0)               r24.0<1>:d    r178.5<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r178.4<0;1,0>:ud  r186.4<0;1,0>:ud {I@2}
(f0.0)  goto (8|M0)                          L7160                  L7160                
L6760:
        mov (8|M0)               r225.0<1>:f   r211.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r211.0<1>:f   r224.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r224.0<1>:f   r210.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r210.0<1>:f   r223.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r223.0<1>:f   r209.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r209.0<1>:f   r222.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r222.0<1>:f   r208.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r208.0<1>:f   r221.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r221.0<1>:f   r207.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r207.0<1>:f   r220.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r220.0<1>:f   r206.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r206.0<1>:f   r219.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r219.0<1>:f   r205.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r205.0<1>:f   r218.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r218.0<1>:f   r204.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r204.0<1>:f   r245.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r245.0<1>:d   r203.0<1;1,0>:d                  {F@1}
        mov (8|M0)               r203.0<1>:d   r226.0<1;1,0>:d                 
        mov (8|M0)               r226.0<1>:d   r176.0<1;1,0>:d                 
        mov (8|M0)               r176.0<1>:d   r227.0<1;1,0>:d                 
        mov (8|M0)               r227.0<1>:d   r175.0<1;1,0>:d                 
        mov (8|M0)               r175.0<1>:d   r228.0<1;1,0>:d                 
        mov (8|M0)               r228.0<1>:d   r174.0<1;1,0>:d                 
        mov (8|M0)               r174.0<1>:d   r229.0<1;1,0>:d                 
        mov (8|M0)               r229.0<1>:d   r173.0<1;1,0>:d                 
        mov (8|M0)               r173.0<1>:d   r230.0<1;1,0>:d                 
        mov (8|M0)               r230.0<1>:d   r172.0<1;1,0>:d                 
        mov (8|M0)               r172.0<1>:d   r231.0<1;1,0>:d                 
        mov (8|M0)               r231.0<1>:d   r171.0<1;1,0>:d                 
        mov (8|M0)               r171.0<1>:d   r232.0<1;1,0>:d                 
        mov (8|M0)               r232.0<1>:d   r170.0<1;1,0>:d                 
        mov (8|M0)               r170.0<1>:d   r233.0<1;1,0>:d                 
        goto (8|M0)                          L7160                  L9176                
L7160:
        join (8|M0)                          L9176                                
L7176:
(W)     shl (1|M0)               r2.3<1>:d     r178.5<0;1,0>:d   4:w              
(W)     and (2|M0)               r24.4<1>:d    r178.4<1;1,0>:d   7:w              
(W)     asr (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     31:w               {I@2}
(W)     shl (1|M0)               r2.5<1>:d     r2.3<0;1,0>:d     2:w              
(W)     shr (1|M0)               r3.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     shr (1|M0)               r2.3<1>:ud    r178.4<0;1,0>:ud  3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r24.5<0;1,0>:d    7:w               {I@5}
(W)     shl (1|M0)               r3.1<1>:d     r2.4<0;1,0>:d     2:w               {I@5}
        addc (8|M0)              r5.0<1>:ud    r2.5<0;1,0>:ud    r242.0<1;1,0>:ud {AccWrEn,Compacted,I@5}
        sync.nop                             null                             {Compacted,$9.src}
(W)     or (1|M0)                r4.0<1>:d     r3.1<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
(W)     mov (1|M0)               r7.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     mov (1|M0)               r11.0<2>:d    r5.1<0;1,0>:d                    {$8.src}
(W)     mov (1|M0)               r2.4<2>:d     r5.2<0;1,0>:d                   
        add3 (8|M0)              r6.0<1>:ud    acc0.0<1;0>:ud    r4.0<0;0>:ud      r241.0<1>:ud     {I@3}
(W)     mov (1|M0)               r4.0<2>:d     r5.3<0;1,0>:d                   
(W)     mov (1|M0)               r7.1<2>:d     r6.0<0;1,0>:d                    {I@2}
(W)     mov (1|M0)               r11.1<2>:f    r6.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r4.1<2>:d     r6.3<0;1,0>:d                   
(W)     mov (1|M0)               r2.5<2>:d     r6.2<0;1,0>:d                   
(W)     mov (2|M0)               r8.0<1>:f     r7.0<1;1,0>:f                    {Compacted,A@2}
        sync.nop                             null                             {Compacted,$7.src}
(W)     mov (2|M0)               r12.0<1>:f    r11.0<1;1,0>:f                   {Compacted,F@2}
(W)     mov (2|M0)               r7.0<1>:f     r4.0<1;1,0>:f                    {Compacted,I@2}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     mov (1|M0)               r4.1<2>:d     r6.6<0;1,0>:d                    {F@1}
        sync.nop                             null                             {Compacted,$5.src}
(W)     send.ugm (1|M0)          r9       r8      null:0  0x0            0x0220D580           {$10} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$6.src}
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x0220D580           {$11} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r8.1<2>:d     r6.4<0;1,0>:d                    {$10.src}
(W)     mov (1|M0)               r8.0<2>:d     r5.4<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$11.src}
(W)     send.ugm (1|M0)          r11      r7      null:0  0x0            0x0220D580           {$12} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     send.ugm (1|M0)          r15      r3      null:0  0x0            0x0220D580           {A@4,$13} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mov (1|M0)               r4.0<2>:d     r5.6<0;1,0>:d                   
(W)     mov (1|M0)               r2.5<2>:f     r6.5<0;1,0>:f                   
(W)     mov (1|M0)               r2.4<2>:d     r5.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r7.0<1>:f     r4.0<1;1,0>:f                    {Compacted,A@2}
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (2|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {A@1}
        mov (8|M0)               r121.0<1>:f   r9.0<1;1,0>:f                    {Compacted,$10.dst}
(W)     mov (2|M0)               r9.0<1>:f     r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r122.0<1>:f   r13.0<1;1,0>:f                   {Compacted,$11.dst}
        mov (8|M0)               r114.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r8.1<2>:d     r6.7<0;1,0>:d                    {F@3}
(W)     mov (1|M0)               r8.0<2>:d     r5.7<0;1,0>:d                   
(W)     send.ugm (1|M0)          r13      r9      null:0  0x0            0x0220D580           {A@1,$14} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r113.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r124.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$12.dst}
(W)     send.ugm (1|M0)          r10      r7      null:0  0x0            0x0220D580           {A@1,$15} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (2|M0)               r9.0<1>:f     r8.0<1;1,0>:f                    {Compacted,A@1}
        mov (8|M0)               r116.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r123.0<1>:f   r15.0<1;1,0>:f                   {Compacted,$13.dst}
        mov (8|M0)               r115.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
(W)     send.ugm (1|M0)          r15      r3      null:0  0x0            0x0220D580           {A@1,$0} // wr:1+0, rd:2; load.ugm.d32x16t.a64
(W)     mul (1|M0)               r3.0<1>:d     r2.3<0;1,0>:d     176:w               {Compacted,$0.src}
        addc (8|M0)              r22.0<1>:ud   r169.0<1;1,0>:ud  r3.0<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r125.0<1>:f   r13.0<1;1,0>:f                   {Compacted,$14.dst}
(W)     send.ugm (1|M0)          r12      r9      null:0  0x0            0x0220D580           {A@1,$1} // wr:1+0, rd:2; load.ugm.d32x16t.a64
        mov (8|M0)               r117.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r119.0<1>:f   r11.0<1;1,0>:f                   {Compacted,$15.dst}
        mov (8|M0)               r127.0<1>:f   r10.0<1;1,0>:f                   {Compacted}
        add (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud  r212.0<1;1,0>:ud {F@2}
        mov (8|M0)               r126.0<1>:f   r15.0<1;1,0>:f                   {Compacted,$0.dst}
        mov (8|M0)               r118.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r128.0<1>:f   r12.0<1;1,0>:f                   {Compacted,$1.dst}
        mov (8|M0)               r120.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
(~f1.1) goto (8|M0)                          L8224                  L8224                
L8024:
        addc (8|M0)              r3.0<1>:ud    r22.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r4.0<2>:d     r22.0<1;1,0>:d                  
        mov (8|M0)               r4.1<2>:d     r11.0<1;1,0>:d                   {I@4}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,F@5}
        send.ugm (8|M0)          r6       r4      null:0  0x0            0x04403580           {A@2,$2} // wr:2+0, rd:4; load.ugm.d32x4.a64
        add (8|M0)               r12.1<2>:ud   r10.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,A@1}
        mov (8|M0)               r12.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (8|M0)          r14      r12     null:0  0x0            0x04804580           {A@1,$4} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r213.0<1>:f   r6.0<1;1,0>:f                    {Compacted,$2.dst}
        mov (8|M0)               r217.0<1>:f   r7.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r216.0<1>:f   r8.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r244.0<1>:f   r9.0<1;1,0>:f                    {Compacted}
        mov (8|M0)               r211.0<1>:f   r14.0<1;1,0>:f                   {Compacted,$4.dst}
        mov (8|M0)               r210.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r209.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r208.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r207.0<1>:f   r18.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r206.0<1>:f   r19.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r205.0<1>:f   r20.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r204.0<1>:f   r21.0<1;1,0>:f                   {Compacted}
L8224:
        join (8|M0)                          L9176                                
L8240:
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r24.0<0;1,0>:d    0:w              
(f1.1)  goto (8|M0)                          L8432                  L8432                
L8272:
        addc (8|M0)              r3.0<1>:ud    r22.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
(W)     shl (1|M0)               r2.3<1>:d     r24.4<0;1,0>:d    4:w              
        add (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  r11.0<1;1,0>:ud 
        addc (8|M0)              r5.0<1>:ud    r3.0<1;1,0>:ud    r2.3<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r4.0<1;1,0>:ud   {Compacted,A@1}
        mov (8|M0)               r8.0<2>:d     r5.0<1;1,0>:d                   
        send.ugm (8|M0)          r10      r8      null:0  0x0            0x04804580           {A@1,$10} // wr:2+0, rd:8; load.ugm.d32x8.a64
        mov (8|M0)               r203.0<1>:f   r10.0<1;1,0>:f                   {Compacted,$10.dst}
        mov (8|M0)               r176.0<1>:f   r11.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r175.0<1>:f   r12.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r174.0<1>:f   r13.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r173.0<1>:f   r14.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r172.0<1>:f   r15.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r171.0<1>:f   r16.0<1;1,0>:f                   {Compacted}
        mov (8|M0)               r170.0<1>:f   r17.0<1;1,0>:f                   {Compacted}
L8432:
        join (8|M0)                          L9176                                
L8448:
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r24.4<0;1,0>:ud   0x4:uw             
(W)     shl (1|M0)               r24.1<1>:d    r24.4<0;1,0>:d    3:w              
(f1.1)  goto (8|M0)                          L8672                  L8672                
L8496:
(W)     add (1|M0)               r2.3<1>:d     r24.1<0;1,0>:d    -32:w               {I@2}
        shr (8|M0)               acc0.0<1>:ud  r217.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@1}
        shr (8|M0)               acc2.0<1>:ud  r216.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               acc4.0<1>:ud  r244.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r4.0<1>:ud    acc0.0<1;1,0>:ud  2:w              
        shr (8|M0)               r5.0<1>:ud    acc2.0<1;1,0>:ud  2:w              
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     48:w               {Compacted,I@2}
        and (8|M0)               r5.0<1>:d     r5.0<1;1,0>:d     48:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    acc4.0<1;0>:ud    r178.3<0;0>:ud    r4.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  acc4.0<1;1,0>:ud  4:w              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    acc0.0<1;0>:ud    r178.3<0;0>:ud    r5.0<1>:ud       {I@3} // s0&s1|s2
        goto (8|M0)                          L8672                  L8736                
L8672:
        join (8|M0)                          L8736                                
L8688:
        shr (8|M0)               r3.0<1>:ud    r217.0<1;1,0>:ud  r24.1<0;1,0>:d  
        shr (8|M0)               r4.0<1>:ud    r216.0<1;1,0>:ud  r24.1<0;1,0>:d  
        and (8|M0)               r6.0<1>:d     r3.0<1;1,0>:d     63:w               {Compacted,I@2}
        and (8|M0)               r3.0<1>:d     r4.0<1;1,0>:d     63:w               {Compacted,I@2}
L8736:
        join (8|M0)                          L9176                                
L8752:
(W)     shl (1|M0)               r2.3<1>:d     r178.4<0;1,0>:d   2:w              
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     8:w               {Compacted,I@3}
        mov (8|M0)               r225.0<1>:f   r211.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r224.0<1>:f   r210.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r223.0<1>:f   r209.0<1;1,0>:f                  {Compacted}
(W)     and (1|M0)               r4.0<1>:d     r2.3<0;1,0>:d     4:w               {Compacted,I@2}
        mov (8|M0)               r222.0<1>:f   r208.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r221.0<1>:f   r207.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r220.0<1>:f   r206.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r219.0<1>:f   r205.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r218.0<1>:f   r204.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r245.0<1>:f   r203.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r226.0<1>:f   r176.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r227.0<1>:f   r175.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r228.0<1>:f   r174.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r229.0<1>:f   r173.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r230.0<1>:f   r172.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r231.0<1>:f   r171.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r232.0<1>:f   r170.0<1;1,0>:f                  {Compacted}
        shr (8|M0)               r211.0<1>:ud  r211.0<1;1,0>:ud  r24.4<0;1,0>:d  
        shr (8|M0)               r210.0<1>:ud  r210.0<1;1,0>:ud  r24.4<0;1,0>:d  
        shr (8|M0)               r209.0<1>:ud  r209.0<1;1,0>:ud  r24.4<0;1,0>:d  
        or (8|M0)                r243.0<1>:d   r6.0<1;1,0>:d     r3.0<1;1,0>:d    {Compacted,I@5}
        shr (8|M0)               r208.0<1>:ud  r208.0<1;1,0>:ud  r24.4<0;1,0>:d  
        shr (8|M0)               r207.0<1>:ud  r207.0<1;1,0>:ud  r24.4<0;1,0>:d  
        shr (8|M0)               r206.0<1>:ud  r206.0<1;1,0>:ud  r24.4<0;1,0>:d   {F@7}
        shr (8|M0)               r205.0<1>:ud  r205.0<1;1,0>:ud  r24.4<0;1,0>:d   {F@7}
        shr (8|M0)               r204.0<1>:ud  r204.0<1;1,0>:ud  r24.4<0;1,0>:d   {F@7}
        shr (8|M0)               r203.0<1>:ud  r203.0<1;1,0>:ud  r4.0<0;1,0>:d    {A@7}
        shr (8|M0)               r176.0<1>:ud  r176.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@7}
        shr (8|M0)               r175.0<1>:ud  r175.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@6}
        shr (8|M0)               r174.0<1>:ud  r174.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@5}
        shr (8|M0)               r173.0<1>:ud  r173.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@4}
        shr (8|M0)               r172.0<1>:ud  r172.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@3}
        shr (8|M0)               r171.0<1>:ud  r171.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@2}
        shr (8|M0)               r170.0<1>:ud  r170.0<1;1,0>:ud  r4.0<0;1,0>:d    {F@1}
L9176:
        join (8|M0)                          L15920                                
L9192:
(W)     mul (1|M0)               r2.3<1>:d     r24.0<0;1,0>:d    17920:w              
(W)     mov (1|M0)               r23.0<1>:d    268451840:d                              
(W)     mov (1|M0)               r26.0<1>:d    268452352:d                              
(W)     mov (1|M0)               r80.0<1>:d    268453120:d                              
(W)     or (1|M0)                r2.4<1>:d     r2.3<0;1,0>:d     268435456:d               {I@4}
        add3 (8|M0)              r24.0<1>:d    r2.3<0;0>:d       r240.0<1;0>:d     r23.0<0>:d       {I@4}
        add3 (8|M0)              r27.0<1>:d    r2.3<0;0>:d       r240.0<1;0>:d     r26.0<0>:d       {I@4}
(W)     add (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     r246.2<0;1,0>:d  {I@3}
        send.slm (8|M0)          r25      r24     null:0  0x0            0x02100500           {A@3,$11} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r28      r27     null:0  0x0            0x02100500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32.a32
(W)     add3 (1|M0)              r27.0<1>:d    r2.4<0;0>:d       r186.1<0;0>:d     8960:w               {$12.src}
(W)     mov (1|M0)               r3.0<1>:ud    r2.5<0;1,0>:ud                   {I@2}
(W)     or (1|M0)                r13.0<1>:d    r2.5<0;1,0>:d     256:w               {Compacted,$6.src}
(W)     add (1|M0)               r2.5<1>:d     r2.4<0;1,0>:d     r246.1<0;1,0>:d 
(W)     send.slm (1|M0)          r72      r27     null:0  0x0            0x0240E500           {A@4,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$9.src}
(W)     send.slm (1|M0)          r4       r3      null:0  0x0            0x0240E500           {A@3,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {$7.src}
        add3 (8|M0)              r3.0<1>:d     r2.3<0;0>:d       r239.0<1;0>:d     r23.0<0>:d       {$14.src}
(W)     mov (1|M0)               r23.0<1>:d    268443648:d                              
(W)     send.slm (1|M0)          r14      r13     null:0  0x0            0x0240E500           {A@5,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw             
        sync.allrd                           ($5,$8)                
(W)     send.slm (1|M0)          r8       r12     null:0  0x0            0x0240E500           {A@4,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r29      r3      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r12.0<1>:d    r2.3<0;0>:d       r239.0<1;0>:d     r26.0<0>:d       {$0.src}
        sync.nop                             null                             {Compacted,$1.src}
(W)     add3 (1|M0)              r3.0<1>:d     r2.3<0;0>:d       r186.1<0;0>:d     r23.0<0>:d       {I@3}
(W)     mov (1|M0)               r13.0<1>:ud   r2.5<0;1,0>:ud                   {$15.src}
(W)     send.slm (1|M0)          r18      r22     null:0  0x0            0x0240E500           {A@4,$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add3 (1|M0)              r26.0<1>:d    r2.4<0;0>:d       r186.1<0;0>:d     8448:w              
        send.slm (8|M0)          r30      r12     null:0  0x0            0x02100500           {A@4,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r48      r3      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     send.slm (1|M0)          r31      r13     null:0  0x0            0x0240E500           {$3} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$3.src}
(W)     add (1|M0)               r13.0<1>:ud   r26.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     send.slm (1|M0)          r52      r12     null:0  0x0            0x0240E500           {A@3,$5} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     or (1|M0)                r24.0<1>:d    r2.5<0;1,0>:d     256:w               {Compacted,$11.src}
(W)     send.slm (1|M0)          r35      r22     null:0  0x0            0x0240E500           {A@3,$7} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r56      r26     null:0  0x0            0x0240E500           {$6} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r60      r13     null:0  0x0            0x0240E500           {A@2,$8} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add3 (1|M0)              r22.0<1>:d    r2.4<0;0>:d       r186.1<0;0>:d     8704:w               {$7.src}
(W)     add (1|M0)               r47.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {I@2}
(W)     send.slm (1|M0)          r39      r24     null:0  0x0            0x0240E500           {$9} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r3.0<1>:ud    r27.0<0;1,0>:ud   0x80:uw              {$10.src}
(W)     mov (1|M0)               r12.0<1>:d    268452864:d                               {$5.src}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r24.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {I@4}
(W)     send.slm (1|M0)          r43      r47     null:0  0x0            0x0240E500           {A@4,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r64      r22     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r76      r3      null:0  0x0            0x0240E500           {A@3,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($5,$10,$14)                
        dpas.8x8 (8|M0)          r84:f         null:f            r4:hf             r48.0:hf         {$0}
(W)     send.slm (1|M0)          r68      r24     null:0  0x0            0x0240E500           {A@1,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.nop                             null                             {Compacted,$7.dst}
        dpas.8x8 (8|M0)          r94:f         null:f            r31:hf            r48.0:hf         {$3}
        add3 (8|M0)              r13.0<1>:d    r2.3<0;0>:d       r238.0<1;0>:d     r80.0<0>:d       {$8.src}
        add3 (8|M0)              r47.0<1>:d    r2.3<0;0>:d       r238.0<1;0>:d     r12.0<0>:d       {$11.src}
(W)     add3 (1|M0)              r48.0<1>:d    r2.3<0;0>:d       r186.0<0;0>:d     r23.0<0>:d       {$3.src}
        add3 (8|M0)              r22.0<1>:d    r2.3<0;0>:d       r237.0<1;0>:d     r12.0<0>:d       {$12.src}
        add3 (8|M0)              r24.0<1>:d    r2.3<0;0>:d       r237.0<1;0>:d     r80.0<0>:d       {$14.src}
        send.slm (8|M0)          r81      r13     null:0  0x0            0x02100500           {A@5,$10} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$6.src}
        send.slm (8|M0)          r26      r47     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
(W)     send.slm (1|M0)          r49      r48     null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r82      r22     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r83      r24     null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$2,$8,$15)                
        dpas.8x8 (8|M0)          r84:f         r84:f             r14:hf            r56.0:hf         {$6}
        add (8|M0)               r26.0<1>:f    r26.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$10.dst}
        sync.allwr                           ($3,$11)                
        dpas.8x8 (8|M0)          r94:f         r94:f             r39:hf            r56.0:hf         {$9}
(W)     add (1|M0)               r57.0<1>:ud   r48.0<0;1,0>:ud   0x80:uw              {$9.src}
(W)     send.slm (1|M0)          r53      r57     null:0  0x0            0x0240E500           {A@1,$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($6,$9,$12,$14)                
        dpas.8x8 (8|M0)          r84:f         r84:f             r4:hf             r64.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r94:f         r94:f             r31:hf            r64.0:hf         {$12}
        sync.allwr                           ($12,$13)                
        dpas.8x8 (8|M0)          r84:f         r84:f             r14:hf            r72.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r94:f         r94:f             r39:hf            r72.0:hf         {$13}
        mad (8|M0)               acc0.0<1>:f   r234.0<1;0>:f     r25.0<1;0>:f      r84.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r167.0<1;0>:f     r25.0<1;0>:f      r85.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r166.0<1;0>:f     r25.0<1;0>:f      r86.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r165.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r164.0<1;0>:f     r25.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r163.0<1;0>:f     r25.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r162.0<1;0>:f     r25.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r161.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               r234.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r26.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r167.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r26.1<0>:f       {Compacted}
        mad (8|M0)               r166.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r26.2<0>:f       {Compacted}
        mad (8|M0)               r165.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r26.3<0>:f       {Compacted}
        mad (8|M0)               r164.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r26.4<0>:f       {Compacted}
        mad (8|M0)               r163.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r26.5<0>:f       {Compacted}
        mad (8|M0)               r162.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r26.6<0>:f       {Compacted}
        mad (8|M0)               r161.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r26.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r168.0<1;0>:f     r29.0<1;0>:f      r94.0<1>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r159.0<1;0>:f     r29.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r158.0<1;0>:f     r29.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r157.0<1;0>:f     r29.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r156.0<1;0>:f     r29.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r155.0<1;0>:f     r29.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r154.0<1;0>:f     r29.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r153.0<1;0>:f     r29.0<1;0>:f      r101.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$1)                
        dpas.8x8 (8|M0)          r92:f         null:f            r4:hf             r49.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r100:f        null:f            r31:hf            r49.0:hf         {$1}
(W)     add3 (1|M0)              r49.0<1>:d    r2.3<0;0>:d       r178.7<0;0>:d     r23.0<0>:d       {$1.src}
        mad (8|M0)               r168.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r26.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r159.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r26.1<0>:f       {Compacted}
        mad (8|M0)               r158.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r26.2<0>:f       {Compacted}
        mad (8|M0)               r157.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r26.3<0>:f       {Compacted}
        mad (8|M0)               r156.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r26.4<0>:f       {Compacted}
        mad (8|M0)               r155.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r26.5<0>:f       {Compacted}
        mad (8|M0)               r154.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r26.6<0>:f       {Compacted}
        mad (8|M0)               r153.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r26.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r186.0<0;0>:d     8448:w              
(W)     add3 (1|M0)              r13.0<1>:d    r2.4<0;0>:d       r186.0<0;0>:d     8704:w              
(W)     add3 (1|M0)              r24.0<1>:d    r2.4<0;0>:d       r186.0<0;0>:d     8960:w               {$4.src}
(W)     add (1|M0)               r50.0<1>:ud   r49.0<0;1,0>:ud   0x80:uw              {I@4}
        add (8|M0)               r47.0<1>:f    r82.0<1;1,0>:f    r83.0<1;1,0>:f   {Compacted,$4.dst}
(W)     add (1|M0)               r27.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r58      r3      null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@4}
(W)     send.slm (1|M0)          r66      r13     null:0  0x0            0x0240E500           {$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r26.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {A@4}
(W)     send.slm (1|M0)          r62      r27     null:0  0x0            0x0240E500           {A@3,$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r84      r24     null:0  0x0            0x0240E500           {$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r70      r22     null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r88      r26     null:0  0x0            0x0240E500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$10,$12)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r14:hf            r58.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r100:f        r100:f            r39:hf            r58.0:hf         {$1}
        sync.nop                             null                             {Compacted,$1.src}
(W)     send.slm (1|M0)          r58      r49     null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r62      r50     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$11,$14)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r4:hf             r66.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r100:f        r100:f            r31:hf            r66.0:hf         {$11}
        sync.allwr                           ($11,$13,$15)                
        dpas.8x8 (8|M0)          r92:f         r92:f             r14:hf            r84.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r100:f        r100:f            r39:hf            r84.0:hf         {$13}
        mad (8|M0)               acc0.0<1>:f   r160.0<1;0>:f     r25.0<1;0>:f      r92.0<1>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r151.0<1;0>:f     r25.0<1;0>:f      r93.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r150.0<1;0>:f     r25.0<1;0>:f      r94.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r149.0<1;0>:f     r25.0<1;0>:f      r95.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r148.0<1;0>:f     r25.0<1;0>:f      r96.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r147.0<1;0>:f     r25.0<1;0>:f      r97.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r146.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r145.0<1;0>:f     r25.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               r160.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r47.0<0>:f       {Compacted,F@7}
        mad (8|M0)               r151.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r47.1<0>:f       {Compacted}
        mad (8|M0)               r150.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r47.2<0>:f       {Compacted}
        mad (8|M0)               r149.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r47.3<0>:f       {Compacted}
        mad (8|M0)               r148.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r47.4<0>:f       {Compacted}
        mad (8|M0)               r147.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r47.5<0>:f       {Compacted}
        mad (8|M0)               r146.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r47.6<0>:f       {Compacted}
        mad (8|M0)               r145.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r47.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r152.0<1;0>:f     r29.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r143.0<1;0>:f     r29.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r142.0<1;0>:f     r29.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r141.0<1;0>:f     r29.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r140.0<1;0>:f     r29.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r139.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r138.0<1;0>:f     r29.0<1;0>:f      r106.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r137.0<1;0>:f     r29.0<1;0>:f      r107.0<1>:f      {Compacted}
        sync.nop                             null                             {Compacted,A@1}
        sync.allwr                           ($0,$2)                
        dpas.8x8 (8|M0)          r97:f         null:f            r4:hf             r58.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r105:f        null:f            r31:hf            r58.0:hf         {$0}
        mad (8|M0)               r152.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r47.0<0>:f       {Compacted}
        mad (8|M0)               r143.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r47.1<0>:f       {Compacted}
        mad (8|M0)               r142.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r47.2<0>:f       {Compacted}
        mad (8|M0)               r141.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r47.3<0>:f       {Compacted}
        mad (8|M0)               r140.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r47.4<0>:f       {Compacted}
        mad (8|M0)               r139.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r47.5<0>:f       {Compacted}
        mad (8|M0)               r138.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r47.6<0>:f       {Compacted}
        mad (8|M0)               r137.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r47.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r178.7<0;0>:d     8448:w              
(W)     add3 (1|M0)              r22.0<1>:d    r2.4<0;0>:d       r178.7<0;0>:d     8704:w              
(W)     add3 (1|M0)              r26.0<1>:d    r2.4<0;0>:d       r178.7<0;0>:d     8960:w              
        add3 (8|M0)              r47.0<1>:d    r2.3<0;0>:d       r236.0<1;0>:d     r12.0<0>:d       {A@1}
(W)     add (1|M0)               r13.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@4}
(W)     send.slm (1|M0)          r66      r3      null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r24.0<1>:ud   r22.0<0;1,0>:ud   0x80:uw              {I@4}
(W)     send.slm (1|M0)          r81      r22     null:0  0x0            0x0240E500           {$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r27.0<1>:ud   r26.0<0;1,0>:ud   0x80:uw              {I@4}
(W)     send.slm (1|M0)          r70      r13     null:0  0x0            0x0240E500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r89      r26     null:0  0x0            0x0240E500           {$12} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r85      r24     null:0  0x0            0x0240E500           {A@2,$13} // wr:1+0, rd:4; load.slm.d32x32t.a32
        add3 (8|M0)              r3.0<1>:d     r2.3<0;0>:d       r236.0<1;0>:d     r80.0<0>:d       {$4.src}
(W)     send.slm (1|M0)          r93      r27     null:0  0x0            0x0240E500           {A@2,$14} // wr:1+0, rd:4; load.slm.d32x32t.a32
        send.slm (8|M0)          r48      r47     null:0  0x0            0x02100500           {$15} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r22.0<1>:d    r2.3<0;0>:d       r235.0<1;0>:d     r80.0<0>:d       {$10.src}
        add3 (8|M0)              r13.0<1>:d    r2.3<0;0>:d       r235.0<1;0>:d     r12.0<0>:d       {$11.src}
        send.slm (8|M0)          r49      r3      null:0  0x0            0x02100500           {A@3,$1} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r51      r22     null:0  0x0            0x02100500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r50      r13     null:0  0x0            0x02100500           {A@1,$5} // wr:1+0, rd:1; load.slm.d32.a32
        sync.allwr                           ($0,$4,$11)                
        dpas.8x8 (8|M0)          r97:f         r97:f             r14:hf            r66.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r105:f        r105:f            r39:hf            r66.0:hf         {$0}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               r48.0<1>:f    r48.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$15.dst}
(W)     add3 (1|M0)              r49.0<1>:d    r2.3<0;0>:d       r178.6<0;0>:d     r23.0<0>:d       {F@1}
        sync.allwr                           ($2,$5)                
        add (8|M0)               r23.0<1>:f    r50.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,I@1}
(W)     add (1|M0)               r60.0<1>:ud   r49.0<0;1,0>:ud   0x80:uw             
(W)     send.slm (1|M0)          r52      r49     null:0  0x0            0x0240E500           {$4} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r56      r60     null:0  0x0            0x0240E500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($0,$10,$13)                
        dpas.8x8 (8|M0)          r97:f         r97:f             r4:hf             r81.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r105:f        r105:f            r31:hf            r81.0:hf         {$10}
        sync.allwr                           ($10,$12,$14)                
        dpas.8x8 (8|M0)          r97:f         r97:f             r14:hf            r89.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r105:f        r105:f            r39:hf            r89.0:hf         {$12}
        sync.nop                             null                             {Compacted,$11.dst}
        dpas.8x8 (8|M0)          r85:f         null:f            r4:hf             r52.0:hf         {$4}
        mad (8|M0)               acc0.0<1>:f   r144.0<1;0>:f     r25.0<1;0>:f      r97.0<1>:f       {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r135.0<1;0>:f     r25.0<1;0>:f      r98.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r134.0<1;0>:f     r25.0<1;0>:f      r99.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r133.0<1;0>:f     r25.0<1;0>:f      r100.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r132.0<1;0>:f     r25.0<1;0>:f      r101.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r131.0<1;0>:f     r25.0<1;0>:f      r102.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r130.0<1;0>:f     r25.0<1;0>:f      r103.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r129.0<1;0>:f     r25.0<1;0>:f      r104.0<1>:f      {Compacted}
        mad (8|M0)               r144.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r48.0<0>:f       {Compacted}
        mad (8|M0)               r135.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r134.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r133.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r131.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r130.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r48.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r136.0<1;0>:f     r29.0<1;0>:f      r105.0<1>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r201.0<1;0>:f     r29.0<1;0>:f      r106.0<1>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r200.0<1;0>:f     r29.0<1;0>:f      r107.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r199.0<1;0>:f     r29.0<1;0>:f      r108.0<1>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r198.0<1;0>:f     r29.0<1;0>:f      r109.0<1>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r197.0<1;0>:f     r29.0<1;0>:f      r110.0<1>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r196.0<1;0>:f     r29.0<1;0>:f      r111.0<1>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r195.0<1;0>:f     r29.0<1;0>:f      r112.0<1>:f      {Compacted}
        mad (8|M0)               r136.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r48.0<0>:f       {Compacted}
        mad (8|M0)               r201.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               r200.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               r199.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r198.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r48.4<0>:f       {Compacted}
        mad (8|M0)               r197.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r48.5<0>:f       {Compacted}
        mad (8|M0)               r196.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r195.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r48.7<0>:f       {Compacted}
(W)     add3 (1|M0)              r24.0<1>:d    r2.4<0;0>:d       r178.6<0;0>:d     8448:w              
(W)     add3 (1|M0)              r3.0<1>:d     r2.4<0;0>:d       r178.6<0;0>:d     8704:w              
(W)     add3 (1|M0)              r13.0<1>:d    r2.4<0;0>:d       r178.6<0;0>:d     8960:w              
(W)     add (1|M0)               r26.0<1>:ud   r24.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     send.slm (1|M0)          r61      r24     null:0  0x0            0x0240E500           {$15} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r12.0<1>:ud   r3.0<0;1,0>:ud    0x80:uw              {I@3}
(W)     send.slm (1|M0)          r69      r3      null:0  0x0            0x0240E500           {$0} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     add (1|M0)               r22.0<1>:ud   r13.0<0;1,0>:ud   0x80:uw              {I@3}
(W)     send.slm (1|M0)          r65      r26     null:0  0x0            0x0240E500           {A@3,$1} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r77      r13     null:0  0x0            0x0240E500           {$2} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r73      r12     null:0  0x0            0x0240E500           {A@2,$10} // wr:1+0, rd:4; load.slm.d32x32t.a32
(W)     send.slm (1|M0)          r81      r22     null:0  0x0            0x0240E500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x32t.a32
        sync.allwr                           ($1,$15)                
        dpas.8x8 (8|M0)          r85:f         r85:f             r14:hf            r61.0:hf         {$4}
        sync.allwr                           ($0,$4,$10)                
        dpas.8x8 (8|M0)          r85:f         r85:f             r4:hf             r69.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r4:f          null:f            r31:hf            r52.0:hf         {$0}
        sync.allwr                           ($0,$2,$11)                
        dpas.8x8 (8|M0)          r85:f         r85:f             r14:hf            r77.0:hf         {Atomic}
        dpas.8x8 (8|M0)          r4:f          r4:f              r39:hf            r61.0:hf         {$2}
        mad (8|M0)               acc0.0<1>:f   r202.0<1;0>:f     r25.0<1;0>:f      r85.0<1>:f       {Compacted,$2.dst}
        mad (8|M0)               acc1.0<1>:f   r193.0<1;0>:f     r25.0<1;0>:f      r86.0<1>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r192.0<1;0>:f     r25.0<1;0>:f      r87.0<1>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r191.0<1;0>:f     r25.0<1;0>:f      r88.0<1>:f       {Compacted}
        mad (8|M0)               acc4.0<1>:f   r190.0<1;0>:f     r25.0<1;0>:f      r89.0<1>:f       {Compacted}
        mad (8|M0)               acc5.0<1>:f   r189.0<1;0>:f     r25.0<1;0>:f      r90.0<1>:f       {Compacted}
        mad (8|M0)               acc6.0<1>:f   r188.0<1;0>:f     r25.0<1;0>:f      r91.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r187.0<1;0>:f     r25.0<1;0>:f      r92.0<1>:f       {Compacted}
        dpas.8x8 (8|M0)          r4:f          r4:f              r31:hf            r69.0:hf         {$12}
        mad (8|M0)               r202.0<1>:f   acc0.0<1;0>:f     r28.0<1;0>:f      r23.0<0>:f       {Compacted}
        mad (8|M0)               r193.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r23.1<0>:f       {Compacted}
        mad (8|M0)               r192.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r23.2<0>:f       {Compacted}
        mad (8|M0)               r191.0<1>:f   acc3.0<1;0>:f     r28.0<1;0>:f      r23.3<0>:f       {Compacted}
        mad (8|M0)               r190.0<1>:f   acc4.0<1;0>:f     r28.0<1;0>:f      r23.4<0>:f       {Compacted}
        mad (8|M0)               r189.0<1>:f   acc5.0<1;0>:f     r28.0<1;0>:f      r23.5<0>:f       {Compacted}
        mad (8|M0)               r188.0<1>:f   acc6.0<1;0>:f     r28.0<1;0>:f      r23.6<0>:f       {Compacted}
        mad (8|M0)               r187.0<1>:f   acc7.0<1;0>:f     r28.0<1;0>:f      r23.7<0>:f       {Compacted}
        dpas.8x8 (8|M0)          r4:f          r4:f              r39:hf            r77.0:hf         {$12}
        mad (8|M0)               acc0.0<1>:f   r194.0<1;0>:f     r29.0<1;0>:f      r4.0<1>:f        {Compacted,$12.dst}
        mad (8|M0)               acc1.0<1>:f   r185.0<1;0>:f     r29.0<1;0>:f      r5.0<1>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r184.0<1;0>:f     r29.0<1;0>:f      r6.0<1>:f        {Compacted}
        mad (8|M0)               acc3.0<1>:f   r183.0<1;0>:f     r29.0<1;0>:f      r7.0<1>:f        {Compacted}
        mad (8|M0)               acc4.0<1>:f   r182.0<1;0>:f     r29.0<1;0>:f      r8.0<1>:f        {Compacted}
        mad (8|M0)               acc5.0<1>:f   r181.0<1;0>:f     r29.0<1;0>:f      r9.0<1>:f        {Compacted}
        mad (8|M0)               acc6.0<1>:f   r180.0<1;0>:f     r29.0<1;0>:f      r10.0<1>:f       {Compacted}
        mad (8|M0)               acc7.0<1>:f   r179.0<1;0>:f     r29.0<1;0>:f      r11.0<1>:f       {Compacted}
        mad (8|M0)               r194.0<1>:f   acc0.0<1;0>:f     r30.0<1;0>:f      r23.0<0>:f       {Compacted}
        mad (8|M0)               r185.0<1>:f   acc1.0<1;0>:f     r30.0<1;0>:f      r23.1<0>:f       {Compacted}
        mad (8|M0)               r184.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r23.2<0>:f       {Compacted}
        mad (8|M0)               r183.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r23.3<0>:f       {Compacted}
        mad (8|M0)               r182.0<1>:f   acc4.0<1;0>:f     r30.0<1;0>:f      r23.4<0>:f       {Compacted}
        mad (8|M0)               r181.0<1>:f   acc5.0<1;0>:f     r30.0<1;0>:f      r23.5<0>:f       {Compacted}
        mad (8|M0)               r180.0<1>:f   acc6.0<1;0>:f     r30.0<1;0>:f      r23.6<0>:f       {Compacted}
        mad (8|M0)               r179.0<1>:f   acc7.0<1;0>:f     r30.0<1;0>:f      r23.7<0>:f       {Compacted}
(~f0.0) goto (8|M0)                          L15384                  L15384                
L12960:
        shl (8|M0)               r7.0<1>:d     r211.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r210.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r9.0<1>:d     r209.0<1;1,0>:d   4:w               {Compacted,F@7}
        shl (8|M0)               r13.0<1>:d    r205.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r10.0<1>:d    r208.0<1;1,0>:d   4:w               {Compacted,F@7}
        and (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     269488144:d               {I@5}
        and (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     269488144:d               {I@5}
        shl (8|M0)               r12.0<1>:d    r206.0<1;1,0>:d   4:w               {Compacted}
        shl (8|M0)               r14.0<1>:d    r204.0<1;1,0>:d   4:w               {Compacted}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r7.0<1>:ud    r203.0<1;0>:ud    r178.0<0;0>:ud    r7.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r15.0<1>:ud   r176.0<1;0>:ud    r178.0<0;0>:ud    r8.0<1>:ud       {I@6} // s0&s1|s2
        bfn.0xF8 (8|M0)          r16.0<1>:ud   r175.0<1;0>:ud    r178.0<0;0>:ud    r9.0<1>:ud       {I@6} // s0&s1|s2
        and (8|M0)               r10.0<1>:d    r10.0<1;1,0>:d    269488144:d              
        and (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    269488144:d               {I@7}
        shl (8|M0)               r11.0<1>:d    r207.0<1;1,0>:d   4:w               {Compacted,F@7}
        and (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r171.0<1;0>:ud    r178.0<0;0>:ud    r13.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r22.0<2>:hf   r7.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r30.0<4>:ub   r7.1<4;1,0>:ub                   {F@2}
        mov (8|M0)               r32.0<4>:ub   r7.2<4;1,0>:ub                  
        mov (8|M0)               r8.0<4>:ub    r7.3<4;1,0>:ub                  
        mov (8|M0)               r13.0<4>:ub   r15.3<4;1,0>:ub                  {I@7}
        mov (8|M0)               r7.0<4>:ub    r16.1<4;1,0>:ub                  {A@1}
        bfn.0xF8 (8|M0)          r17.0<1>:ud   r174.0<1;0>:ud    r178.0<0;0>:ud    r10.0<1>:ud      {I@7} // s0&s1|s2
        bfn.0xF8 (8|M0)          r19.0<1>:ud   r172.0<1;0>:ud    r178.0<0;0>:ud    r12.0<1>:ud      {I@7} // s0&s1|s2
        and (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    269488144:d               {I@7}
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r170.0<1;0>:ud    r178.0<0;0>:ud    r14.0<1>:ud      {I@7} // s0&s1|s2
        mov (8|M0)               r12.0<4>:ub   r15.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<4>:ub   r15.1<4;1,0>:ub                 
        mov (8|M0)               r9.0<2>:hf    r8.0<4;1,0>:ub                   {I@7}
        mov (8|M0)               r14.0<2>:hf   r13.0<4;1,0>:ub                  {A@3}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                  
        mov (8|M0)               r7.0<4>:ub    r17.3<4;1,0>:ub                  {F@1}
        bfn.0xF8 (8|M0)          r18.0<1>:ud   r173.0<1;0>:ud    r178.0<0;0>:ud    r11.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r25.0<2>:hf   r12.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r26.0<2>:hf   r16.0<4;1,0>:ub                 
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {A@1}
        mov (8|M0)               r25.1<2>:uw   r14.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r26.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r10.0<4>:ub   r16.3<4;1,0>:ub                  {F@1}
        mov (8|M0)               r14.0<4>:ub   r17.2<4;1,0>:ub                 
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@3}
        mov (8|M0)               r23.0<2>:hf   r32.0<4;1,0>:ub                 
        mov (8|M0)               r7.0<4>:ub    r19.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r24.0<2>:hf   r15.0<4;1,0>:ub                 
        mov (8|M0)               r23.1<2>:uw   r9.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r24.1<2>:uw   r11.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r9.0<4>:ub    r16.2<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r17.1<4;1,0>:ub                 
        mov (8|M0)               r29.0<2>:hf   r14.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r11.0<2>:hf   r10.0<4;1,0>:ub                  {I@3}
        mov (8|M0)               r29.1<2>:uw   r8.0<2;1,0>:uw                   {F@2}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {I@1}
        mov (8|M0)               r7.0<4>:ub    r20.3<4;1,0>:ub                  {F@1}
(W)     bfn.0x78 (1|M0)          r2.3<1>:ud    r178.5<0;0>:ud    r178.2<0;0>:ud    r178.2<0>:ud     // (~s0|~s1)^~s2
        mov (8|M0)               r27.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r31.0<2>:hf   r30.0<4;1,0>:ub                 
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                 
        mov (8|M0)               r27.1<2>:uw   r11.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r32.0<2>:hf   r19.0<4;1,0>:ub                 
        mov (8|M0)               r12.0<4>:ub   r18.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r11.0<4>:ub   r18.2<4;1,0>:ub                 
        mov (8|M0)               r9.0<4>:ub    r18.1<4;1,0>:ub                 
        mov (8|M0)               r32.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r8.0<2>:hf    r7.0<4;1,0>:ub                   {A@1}
        mov (8|M0)               r28.0<2>:hf   r17.0<4;1,0>:ub                 
(W)     mul (1|M0)               r7.0<1>:d     r2.3<0;1,0>:d     17920:w               {F@2}
        mov (8|M0)               r22.1<2>:uw   r31.0<2;1,0>:uw                 
        mov (8|M0)               r28.1<2>:uw   r13.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r31.0<2>:hf   r11.0<4;1,0>:ub                  {I@2}
        mov (8|M0)               r13.0<2>:hf   r12.0<4;1,0>:ub                  {I@1}
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                  
        mov (8|M0)               r11.0<4>:ub   r20.1<4;1,0>:ub                  {F@3}
        mov (8|M0)               r9.0<4>:ub    r19.3<4;1,0>:ub                  {F@1}
(W)     or (1|M0)                r7.1<1>:d     r7.0<0;1,0>:d     268435456:d              
        mov (8|M0)               r30.0<2>:hf   r18.0<4;1,0>:ub                 
        mov (8|M0)               r31.1<2>:uw   r13.0<2;1,0>:uw                 
        mov (8|M0)               r14.0<4>:ub   r19.2<4;1,0>:ub                 
        mov (8|M0)               r30.1<2>:uw   r10.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r12.0<2>:hf   r11.0<4;1,0>:ub                  {I@6}
        mov (8|M0)               r13.0<4>:ub   r20.2<4;1,0>:ub                 
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {A@2}
        mov (8|M0)               r11.0<4>:ub   r21.3<4;1,0>:ub                  {F@2}
        mov (8|M0)               r3.0<1>:f     r213.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r7.2<1>:d     r7.1<0;1,0>:d     r186.2<0;1,0>:d 
        mov (8|M0)               r9.0<4>:ub    r21.1<4;1,0>:ub                  {F@2}
        mov (8|M0)               r34.0<2>:hf   r20.0<4;1,0>:ub                 
        mov (8|M0)               r33.0<2>:hf   r14.0<4;1,0>:ub                 
        mov (8|M0)               r35.0<2>:hf   r13.0<4;1,0>:ub                  {I@4}
        mov (8|M0)               r34.1<2>:uw   r12.0<2;1,0>:uw                  {F@3}
        mov (8|M0)               r33.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r14.0<4>:ub   r21.2<4;1,0>:ub                 
        mov (8|M0)               r35.1<2>:uw   r8.0<2;1,0>:uw                   {F@1}
        mov (8|M0)               r12.0<2>:hf   r11.0<4;1,0>:ub                  {A@4}
        mov (8|M0)               r16.0<1>:uw   r3.1<2;1,0>:uw                  
        mov (8|M0)               r10.0<2>:hf   r9.0<4;1,0>:ub                   {I@4}
(W)     mov (1|M0)               r8.0<1>:ud    r7.2<0;1,0>:ud                  
        mov (8|M0)               r11.0<1>:uw   r3.0<2;1,0>:uw                   {F@2}
(W)     mov (8|M0)               r3.0<1>:f     7.826805e-03:f                               {A@1}
        mov (8|M0)               r36.0<2>:hf   r21.0<4;1,0>:ub                 
        mov (8|M0)               r37.0<2>:hf   r14.0<4;1,0>:ub                 
(W)     send.slm (1|M0)          null     r8      r22:8   0x0            0x0200E704           {$13} // wr:1+8, rd:0; store.slm.d64x32t.a32
(W)     or (1|M0)                r9.0<1>:d     r7.2<0;1,0>:d     256:w               {Compacted,F@4}
        mov (8|M0)               r36.1<2>:uw   r10.0<2;1,0>:uw                  {F@2}
        mov (8|M0)               r37.1<2>:uw   r12.0<2;1,0>:uw                  {F@1}
        mov (8|M0)               r19.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r20.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r21.0<1>:d    r3.2<0;1,0>:d                   
        mov (8|M0)               r22.0<1>:d    r3.3<0;1,0>:d                    {$13.src}
        mov (8|M0)               r23.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r24.0<1>:d    r3.5<0;1,0>:d                   
        mov (8|M0)               r25.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r26.0<1>:d    r3.7<0;1,0>:d                   
(W)     send.slm (1|M0)          null     r9      r30:8   0x0            0x0200E704           {A@7,$14} // wr:1+8, rd:0; store.slm.d64x32t.a32
        mov (8|M0)               r38.0<1>:d    r3.3<0;1,0>:d                   
        mov (8|M0)               r39.0<1>:d    r3.4<0;1,0>:d                   
        mov (8|M0)               r40.0<1>:d    r3.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$14.src}
        dpas.8x8 (8|M0)          r27:f         null:f            r19:hf            r121.0:hf        {$15}
        mov (8|M0)               r41.0<1>:d    r3.6<0;1,0>:d                   
        mov (8|M0)               r42.0<1>:d    r3.7<0;1,0>:d                   
        mov (8|M0)               r35.0<1>:f    r3.0<0;1,0>:f                    {Compacted}
        mov (8|M0)               r36.0<1>:d    r3.1<0;1,0>:d                   
        mov (8|M0)               r37.0<1>:d    r3.2<0;1,0>:d                   
(W)     mov (1|M0)               f1.1<1>:uw    r246.14<0;1,0>:uw               
        shr (8|M0)               r8.0<1>:ud    r243.0<1;1,0>:ud  8:w              
        and (8|M0)               r10.0<1>:d    r243.0<1;1,0>:d   255:w               {Compacted}
(W)     mov (1|M0)               r9.0<1>:f     0x10004200:f                              
(W)     mov (1|M0)               r14.0<1>:f    0x10004000:f                              
        mov (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:hf                 
        mov (8|M0)               r18.0<1>:f    r8.0<1;1,0>:ud                   {Compacted,I@2}
        mov (8|M0)               r13.0<1>:f    r10.0<1;1,0>:ud                  {Compacted,I@1}
        mov (8|M0)               acc1.0<1>:f   r16.0<1;1,0>:hf                 
        add3 (8|M0)              r10.0<1>:d    r7.0<0;0>:d       r215.0<1;0>:d     r9.0<0>:d        {A@2}
        add3 (8|M0)              r15.0<1>:d    r7.0<0;0>:d       r215.0<1;0>:d     r14.0<0>:d      
(W)     add3 (1|M0)              r11.0<1>:d    r7.0<0;0>:d       r246.0<0;0>:d     r178.1<0>:d     
        mul (8|M0)               r12.0<1>:f    acc0.0<1;1,0>:f   r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r18.0<1>:f    -acc1.0<1;1,0>:f  r18.0<1;1,0>:f   {Compacted}
(W)     add3 (1|M0)              r13.0<1>:d    r7.1<0;0>:d       r186.7<0;0>:d     8448:w               {F@2}
        dpas.8x8 (8|M0)          r27:f         r27:f             r35:hf            r113.0:hf        {$15}
        send.slm (8|M0)          null     r15     r12:1   0x0            0x02000504           {A@3,$7} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,F@1}
        send.slm (8|M0)          null     r10     r18:1   0x0            0x02000504           {$0} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,I@2}
(W)     send.slm (1|M0)          null     r11     r121:8  0x0            0x0200E704           {$1} // wr:1+8, rd:0; store.slm.d64x32t.a32
        add3 (8|M0)              r11.0<1>:d    r7.0<0;0>:d       r246.3<0;0>:d     r214.0<1>:d      {$1.src}
(W)     send.slm (1|M0)          null     r13     r113:8  0x0            0x0200E704           {A@2,$6} // wr:1+8, rd:0; store.slm.d64x32t.a32
(f1.1)  sel (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    r27.0<1;1,0>:f   {$15.dst}
(W)     mov (1|M0)               f1.1<1>:uw    r246.15<0;1,0>:uw                {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r247.0<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r247.1<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     mov (1|M0)               f1.1<1>:uw    r247.2<0;1,0>:uw                 {F@1}
(f1.1)  sel (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f1.0)  sel (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    acc0.0<1;1,0>:f 
(f0.1)  sel (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f    acc0.0<1;1,0>:f  {$0.src}
        send.slm (8|M0)          null     r11     r10:1   0x0            0x02000504           {A@1,$8} // wr:1+1, rd:0; store.slm.d32.a32
L15384:
        join (8|M0)                          L15920                                
L15400:
(W)     send.slm (1|M0)          r3       r177    null:0  0x0            0x0210001F           {$2} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r4.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r4.10<1>:ub   r177.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$2.dst}
(W)     send.gtwy (1|M0)         null     r4      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(~f0.0) goto (8|M0)                          L15920                  L15920                
L15504:
        mov (8|M0)               r233.0<1>:f   r170.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r170.0<1>:f   r232.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r232.0<1>:f   r171.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r171.0<1>:f   r231.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r231.0<1>:f   r172.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r172.0<1>:f   r230.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r230.0<1>:f   r173.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r173.0<1>:f   r229.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r229.0<1>:f   r174.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r174.0<1>:f   r228.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r228.0<1>:f   r175.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r175.0<1>:f   r227.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r227.0<1>:f   r176.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r176.0<1>:f   r226.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r226.0<1>:f   r203.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r203.0<1>:f   r245.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r245.0<1>:d   r204.0<1;1,0>:d                  {F@1}
        mov (8|M0)               r204.0<1>:d   r218.0<1;1,0>:d                 
        mov (8|M0)               r218.0<1>:d   r205.0<1;1,0>:d                 
        mov (8|M0)               r205.0<1>:d   r219.0<1;1,0>:d                 
        mov (8|M0)               r219.0<1>:d   r206.0<1;1,0>:d                 
        mov (8|M0)               r206.0<1>:d   r220.0<1;1,0>:d                 
        mov (8|M0)               r220.0<1>:d   r207.0<1;1,0>:d                 
        mov (8|M0)               r207.0<1>:d   r221.0<1;1,0>:d                 
        mov (8|M0)               r221.0<1>:d   r208.0<1;1,0>:d                 
        mov (8|M0)               r208.0<1>:d   r222.0<1;1,0>:d                 
        mov (8|M0)               r222.0<1>:d   r209.0<1;1,0>:d                 
        mov (8|M0)               r209.0<1>:d   r223.0<1;1,0>:d                 
        mov (8|M0)               r223.0<1>:d   r210.0<1;1,0>:d                 
        mov (8|M0)               r210.0<1>:d   r224.0<1;1,0>:d                 
        mov (8|M0)               r224.0<1>:d   r211.0<1;1,0>:d                 
(W)     mov (1|M0)               r178.5<1>:d   r178.4<0;1,0>:d                 
        mov (8|M0)               r211.0<1>:d   r225.0<1;1,0>:d                 
(W)     jmpi                                 L6704                                
L15920:
        join (8|M0)                          L16704                                
L15936:
        mov (8|M0)               r176.0<1>:ud  r161.0<1;1,0>:ud                
        mov (8|M0)               r161.0<1>:ud  r168.0<1;1,0>:ud                
        mov (8|M0)               r168.0<1>:ud  r153.0<1;1,0>:ud                
        mov (8|M0)               r153.0<1>:ud  r160.0<1;1,0>:ud                
        mov (8|M0)               r160.0<1>:ud  r145.0<1;1,0>:ud                
        mov (8|M0)               r170.0<1>:ud  r167.0<1;1,0>:ud                
        mov (8|M0)               r171.0<1>:ud  r166.0<1;1,0>:ud                
        mov (8|M0)               r172.0<1>:ud  r165.0<1;1,0>:ud                
        mov (8|M0)               r173.0<1>:ud  r164.0<1;1,0>:ud                
        mov (8|M0)               r174.0<1>:ud  r163.0<1;1,0>:ud                
        mov (8|M0)               r175.0<1>:ud  r162.0<1;1,0>:ud                
        mov (8|M0)               r145.0<1>:ud  r152.0<1;1,0>:ud                
        mov (8|M0)               r167.0<1>:ud  r154.0<1;1,0>:ud                
        mov (8|M0)               r166.0<1>:ud  r155.0<1;1,0>:ud                
        mov (8|M0)               r165.0<1>:ud  r156.0<1;1,0>:ud                
        mov (8|M0)               r164.0<1>:ud  r157.0<1;1,0>:ud                
        mov (8|M0)               r163.0<1>:ud  r158.0<1;1,0>:ud                
        mov (8|M0)               r162.0<1>:ud  r159.0<1;1,0>:ud                
        mov (8|M0)               r152.0<1>:ud  r137.0<1;1,0>:ud                
        mov (8|M0)               r154.0<1>:ud  r151.0<1;1,0>:ud                
        mov (8|M0)               r155.0<1>:ud  r150.0<1;1,0>:ud                
        mov (8|M0)               r156.0<1>:ud  r149.0<1;1,0>:ud                
        mov (8|M0)               r157.0<1>:ud  r148.0<1;1,0>:ud                
        mov (8|M0)               r158.0<1>:ud  r147.0<1;1,0>:ud                
        mov (8|M0)               r159.0<1>:ud  r146.0<1;1,0>:ud                
        mov (8|M0)               r137.0<1>:ud  r144.0<1;1,0>:ud                
        mov (8|M0)               r151.0<1>:ud  r138.0<1;1,0>:ud                
        mov (8|M0)               r150.0<1>:ud  r139.0<1;1,0>:ud                
        mov (8|M0)               r149.0<1>:ud  r140.0<1;1,0>:ud                
        mov (8|M0)               r148.0<1>:ud  r141.0<1;1,0>:ud                
        mov (8|M0)               r147.0<1>:ud  r142.0<1;1,0>:ud                
        mov (8|M0)               r146.0<1>:ud  r143.0<1;1,0>:ud                
        mov (8|M0)               r144.0<1>:f   r129.0<1;1,0>:f                  {Compacted,I@7}
        mov (8|M0)               r138.0<1>:f   r135.0<1;1,0>:f                  {Compacted,I@6}
        mov (8|M0)               r139.0<1>:f   r134.0<1;1,0>:f                  {Compacted,I@5}
        mov (8|M0)               r140.0<1>:f   r133.0<1;1,0>:f                  {Compacted,I@4}
        mov (8|M0)               r141.0<1>:f   r132.0<1;1,0>:f                  {Compacted,I@3}
        mov (8|M0)               r142.0<1>:f   r131.0<1;1,0>:f                  {Compacted,I@2}
        mov (8|M0)               r143.0<1>:f   r130.0<1;1,0>:f                  {Compacted,I@1}
        mov (8|M0)               r129.0<1>:f   r136.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r169.0<1>:f   r234.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r121.0<1>:f   r202.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r122.0<1>:f   r193.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r123.0<1>:f   r192.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r124.0<1>:f   r191.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r125.0<1>:f   r190.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r126.0<1>:f   r189.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r127.0<1>:f   r188.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r128.0<1>:f   r187.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r113.0<1>:f   r194.0<1;1,0>:f                  {Compacted,$6.src}
        mov (8|M0)               r114.0<1>:f   r185.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r115.0<1>:f   r184.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r116.0<1>:f   r183.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r117.0<1>:f   r182.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r118.0<1>:f   r181.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r119.0<1>:f   r180.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r120.0<1>:f   r179.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r135.0<1>:f   r196.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r134.0<1>:f   r197.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r133.0<1>:f   r198.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r132.0<1>:f   r199.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r131.0<1>:f   r200.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r130.0<1>:f   r201.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r136.0<1>:f   r195.0<1;1,0>:f                  {Compacted}
L16704:
        join (8|M0)                          L16720                                
L16720:
(W)     shl (1|M0)               r2.3<1>:d     r246.4<0;1,0>:d   2:w              
(W)     or (1|M0)                r11.2<1>:d    r246.6<0;1,0>:d   r186.6<0;1,0>:d  {$8.src}
(W)     shr (1|M0)               r2.4<1>:ud    r246.4<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r11.0<1>:ud   r2.3<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@3}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r11.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@3}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r11.6<1>:ud   r3.0<0;0>:ud      r2.4<0;0>:ud      r1.7<0>:ud       {I@1}
(~f0.0) goto (8|M0)                          L31592                  L31592                
L16840:
(W)     shl (1|M0)               r2.3<1>:d     r246.5<0;1,0>:d   5:w              
(W)     add (1|M0)               r11.3<1>:d    r2.0<0;1,0>:d     -r11.2<0;1,0>:d 
        sync.nop                             null                             {Compacted,$7.src}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   r2.3<0;1,0>:ud   {AccWrEn,I@2}
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r11.2<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     mach (1|M0)              r5.0<1>:ud    r11.2<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r11.1<1>:ud   r3.0<0;1,0>:ud    r11.6<0;1,0>:ud  {I@3}
        mov (8|M0)               r3.0<1>:f     r169.0<1;1,0>:f                  {Compacted,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
(W)     shl (1|M0)               r6.1<1>:d     r5.0<0;1,0>:d     2:w               {Compacted,$3.src}
(W)     shl (1|M0)               r11.5<1>:d    r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r4.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r11.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r11.4<1>:d    r6.1<0;1,0>:d     r6.0<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r2.5<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r11.4<0>:ud      {I@2}
        sync.nop                             null                             {Compacted,$5.src}
(W)     mov (2|M0)               r9.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r9      r3:1    0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L18736                  L18736                
L17144:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    2:w              
        mov (8|M0)               r9.0<1>:f     r170.0<1;1,0>:f                  {Compacted,$4.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L18736                  L18736                
L17376:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r171.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L18736                  L18736                
L17608:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r172.0<1;1,0>:f                  {Compacted,$7.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L18736                  L18736                
L17840:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r173.0<1;1,0>:f                  {Compacted,$8.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L18736                  L18736                
L18072:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r174.0<1;1,0>:f                  {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L18736                  L18736                
L18304:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r175.0<1;1,0>:f                  {Compacted,$10.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L18736                  L18736                
L18536:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r176.0<1;1,0>:f                  {Compacted,$11.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L18736:
        join (8|M0)                          L31592                                
L18752:
(W)     shl (1|M0)               r2.3<1>:d     r186.5<0;1,0>:d   5:w              
        mov (8|M0)               r7.0<1>:f     r161.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     or (1|M0)                r3.0<1>:d     r2.3<0;1,0>:d     32:w               {Compacted,I@1}
(W)     addc (1|M0)              r11.0<1>:ud   r11.0<0;1,0>:ud   r3.0<0;1,0>:ud   {AccWrEn,I@1}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r5.0<1>:ud    r11.0<0;1,0>:ud   r11.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     add (1|M0)               r186.0<1>:ud  r4.0<0;1,0>:ud    r11.6<0;1,0>:ud  {Compacted,I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r186.0<0;0>:ud    r11.4<0>:ud      {I@2}
(W)     mov (2|M0)               r8.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L20544                  L20544                
L18928:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($7,$8,$9,$10,$11,$12)                
        mov (8|M0)               r9.0<1>:f     r162.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L20544                  L20544                
L19184:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r163.0<1;1,0>:f                  {Compacted,$14.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L20544                  L20544                
L19416:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r164.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L20544                  L20544                
L19648:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r165.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L20544                  L20544                
L19880:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r166.0<1;1,0>:f                  {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L20544                  L20544                
L20112:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r167.0<1;1,0>:f                  {Compacted,$2.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L20544                  L20544                
L20344:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r168.0<1;1,0>:f                  {Compacted,$3.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L20544:
        join (8|M0)                          L31592                                
L20560:
(W)     shl (1|M0)               r11.4<1>:d    r186.3<0;1,0>:d   3:w              
(W)     mov (1|M0)               r2.3<1>:d     8:w                              
(W)     bfn.0xFE (1|M0)          r11.2<1>:ud   r11.4<0;0>:ud     r2.3<0;0>:ud      r186.6<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r11.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L31592                  L31592                
L20640:
(W)     mul (1|M0)               acc0.0<1>:ud  r11.2<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     add (1|M0)               r11.3<1>:d    r2.0<0;1,0>:d     -r11.2<0;1,0>:d 
        mov (8|M0)               r7.0<1>:f     r153.0<1;1,0>:f                  {Compacted,$13.src}
(W)     mach (1|M0)              r4.0<1>:ud    r11.2<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r11.6<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r12.0<0;1,0>:ud   r11.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r11.5<1>:d    r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r11.1<0;0>:ud     r11.5<0>:ud      {I@2}
(W)     mov (2|M0)               r8.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L22488                  L22488                
L20872:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r154.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L22488                  L22488                
L21128:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r155.0<1;1,0>:f                  {Compacted,$6.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L22488                  L22488                
L21360:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r156.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L22488                  L22488                
L21592:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r157.0<1;1,0>:f                  {Compacted,$7.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L22488                  L22488                
L21824:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r158.0<1;1,0>:f                  {Compacted,$8.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L22488                  L22488                
L22056:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r159.0<1;1,0>:f                  {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L22488                  L22488                
L22288:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r160.0<1;1,0>:f                  {Compacted,$10.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L22488:
        join (8|M0)                          L31592                                
L22504:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   r11.6<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r5.0<1>:f     r145.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r186.0<0;0>:ud    r11.5<0>:ud      {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L24232                  L24232                
L22616:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r146.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L24232                  L24232                
L22872:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r147.0<1;1,0>:f                  {Compacted,$14.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L24232                  L24232                
L23104:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r148.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L24232                  L24232                
L23336:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r149.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L24232                  L24232                
L23568:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r150.0<1;1,0>:f                  {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L24232                  L24232                
L23800:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r151.0<1;1,0>:f                  {Compacted,$2.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L24232                  L24232                
L24032:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r152.0<1;1,0>:f                  {Compacted,$3.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L24232:
        join (8|M0)                          L31592                                
L24248:
(W)     mov (1|M0)               r2.3<1>:d     16:w                              
(W)     bfn.0xFE (1|M0)          r11.2<1>:ud   r11.4<0;0>:ud     r2.3<0;0>:ud      r186.6<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r11.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L31592                  L31592                
L24312:
(W)     mul (1|M0)               acc0.0<1>:ud  r11.2<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     add (1|M0)               r11.3<1>:d    r2.0<0;1,0>:d     -r11.2<0;1,0>:d 
        mov (8|M0)               r7.0<1>:f     r137.0<1;1,0>:f                  {Compacted,$13.src}
(W)     mach (1|M0)              r4.0<1>:ud    r11.2<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r11.6<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     addc (1|M0)              r5.0<1>:ud    r12.0<0;1,0>:ud   r11.6<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r11.5<1>:d    r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r11.1<0;0>:ud     r11.5<0>:ud      {I@2}
(W)     mov (2|M0)               r8.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L26168                  L26168                
L24552:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r138.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L26168                  L26168                
L24808:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r139.0<1;1,0>:f                  {Compacted,$6.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L26168                  L26168                
L25040:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r140.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L26168                  L26168                
L25272:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r141.0<1;1,0>:f                  {Compacted,$7.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L26168                  L26168                
L25504:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r142.0<1;1,0>:f                  {Compacted,$8.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L26168                  L26168                
L25736:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r143.0<1;1,0>:f                  {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L26168                  L26168                
L25968:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r144.0<1;1,0>:f                  {Compacted,$10.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L26168:
        join (8|M0)                          L31592                                
L26184:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   r11.6<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r5.0<1>:f     r129.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r186.0<0;0>:ud    r11.5<0>:ud      {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L27912                  L27912                
L26296:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r130.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L27912                  L27912                
L26552:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r131.0<1;1,0>:f                  {Compacted,$14.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L27912                  L27912                
L26784:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r132.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L27912                  L27912                
L27016:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r133.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L27912                  L27912                
L27248:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r134.0<1;1,0>:f                  {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L27912                  L27912                
L27480:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r135.0<1;1,0>:f                  {Compacted,$2.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L27912                  L27912                
L27712:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r136.0<1;1,0>:f                  {Compacted,$3.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L27912:
        join (8|M0)                          L31592                                
L27928:
(W)     mov (1|M0)               r2.3<1>:d     24:w                              
(W)     bfn.0xFE (1|M0)          r11.2<1>:ud   r11.4<0;0>:ud     r2.3<0;0>:ud      r186.6<0>:ud     {I@1} // s0|s1|s2
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r11.2<0;1,0>:ud   r2.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L31592                  L31592                
L27992:
(W)     mul (1|M0)               acc0.0<1>:ud  r11.2<0;1,0>:ud   r2.4<0;1,0>:uw  
(W)     add (1|M0)               r11.3<1>:d    r2.0<0;1,0>:d     -r11.2<0;1,0>:d 
        mov (8|M0)               r7.0<1>:f     r121.0<1;1,0>:f                  {Compacted,$13.src}
(W)     mach (1|M0)              r4.0<1>:ud    r11.2<0;1,0>:ud   r2.2<0;1,0>:ud   {AccWrEn}
(W)     cmp (8|M0)    (gt)f1.1   null<1>:ud    r11.3<0;1,0>:ud   0x1:uw              {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.4<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     shl (1|M0)               r11.5<1>:d    r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r2.3<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$12.src}
(W)     addc (1|M0)              r5.0<1>:ud    r12.0<0;1,0>:ud   r11.5<0;1,0>:ud  {AccWrEn,I@2}
(W)     or (1|M0)                r11.4<1>:d    r2.4<0;1,0>:d     r2.3<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r5.2<2>:d     r5.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r5.3<2>:ud    r6.0<0;0>:ud      r11.1<0;0>:ud     r11.4<0>:ud      {I@2}
(W)     mov (2|M0)               r8.0<1>:ud    r5.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r8      r7:1    0x0            0x0200B784           {A@1,$13} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L29848                  L29848                
L28232:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r122.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$6} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.0)  goto (8|M0)                          L29848                  L29848                
L28488:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r123.0<1;1,0>:f                  {Compacted,$6.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$5} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.1) goto (8|M0)                          L29848                  L29848                
L28720:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r124.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$7} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.0)  goto (8|M0)                          L29848                  L29848                
L28952:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r125.0<1;1,0>:f                  {Compacted,$7.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$8} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L29848                  L29848                
L29184:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r126.0<1;1,0>:f                  {Compacted,$8.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$9} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L29848                  L29848                
L29416:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r127.0<1;1,0>:f                  {Compacted,$9.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$10} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L29848                  L29848                
L29648:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r128.0<1;1,0>:f                  {Compacted,$10.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r12.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r11.1<0;0>:ud     r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$11} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L29848:
        join (8|M0)                          L31592                                
L29864:
(W)     addc (1|M0)              r3.0<1>:ud    r11.0<0;1,0>:ud   r11.5<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r5.0<1>:f     r113.0<1;1,0>:f                  {Compacted}
(W)     mov (1|M0)               r4.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r2.4<2>:d     r3.0<0;1,0>:d                    {I@2}
(W)     add3 (1|M0)              r2.5<2>:ud    r4.0<0;0>:ud      r186.0<0;0>:ud    r11.4<0>:ud      {I@2}
(W)     mov (2|M0)               r6.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r6      r5:1    0x0            0x0200B784           {A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.1) goto (8|M0)                          L31592                  L31592                
L29976:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    1:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    2:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$14,$15)                
        mov (8|M0)               r9.0<1>:f     r114.0<1;1,0>:f                  {Compacted,$5.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
        sync.nop                             null                             {Compacted,$13.src}
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$14} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L31592                  L31592                
L30232:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    2:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x3:uw             
        mov (8|M0)               r9.0<1>:f     r115.0<1;1,0>:f                  {Compacted,$14.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$15} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L31592                  L31592                
L30464:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    3:w              
(W)     cmp (8|M0)    (eq)f0.1   null<1>:d     r11.3<0;1,0>:d    4:w              
        mov (8|M0)               r9.0<1>:f     r116.0<1;1,0>:f                  {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$0} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f0.1)  goto (8|M0)                          L31592                  L31592                
L30696:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    4:w              
(W)     cmp (8|M0)    (gt)f0.0   null<1>:ud    r11.3<0;1,0>:ud   0x5:uw             
        mov (8|M0)               r9.0<1>:f     r117.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$1} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f0.0) goto (8|M0)                          L31592                  L31592                
L30928:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    5:w              
(W)     cmp (8|M0)    (eq)f1.1   null<1>:d     r11.3<0;1,0>:d    6:w              
        mov (8|M0)               r9.0<1>:f     r118.0<1;1,0>:f                  {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$2} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(f1.1)  goto (8|M0)                          L31592                  L31592                
L31160:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    6:w              
(W)     cmp (8|M0)    (gt)f1.0   null<1>:ud    r11.3<0;1,0>:ud   0x7:uw             
        mov (8|M0)               r9.0<1>:f     r119.0<1;1,0>:f                  {Compacted,$2.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a64
(~f1.0) goto (8|M0)                          L31592                  L31592                
L31392:
(W)     or (1|M0)                r2.3<1>:d     r11.2<0;1,0>:d    7:w              
        mov (8|M0)               r9.0<1>:f     r120.0<1;1,0>:f                  {Compacted,$3.src}
(W)     mul (1|M0)               acc0.0<1>:ud  r2.3<0;1,0>:ud    r2.4<0;1,0>:uw   {I@1}
(W)     mach (1|M0)              r4.0<1>:ud    r2.3<0;1,0>:ud    r2.2<0;1,0>:ud   {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.2<1>:d     r4.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shl (1|M0)               r5.0<1>:d     r3.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r5.1<1>:ud    r3.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r7.0<1>:ud    r11.0<0;1,0>:ud   r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     or (1|M0)                r6.0<1>:d     r5.2<0;1,0>:d     r5.1<0;1,0>:d    {I@2}
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r7.2<2>:d     r7.0<0;1,0>:d                    {I@3}
(W)     add3 (1|M0)              r7.3<2>:ud    r8.0<0;0>:ud      r186.0<0;0>:ud    r6.0<0>:ud       {I@2}
(W)     mov (2|M0)               r10.0<1>:ud   r7.2<1;1,0>:ud                   {I@1}
(W)     send.ugm (1|M0)          null     r10     r9:1    0x0            0x0200B784           {A@1,$4} // wr:1+1, rd:0; store.ugm.d64x4t.a64
L31592:
        join (8|M0)                          L31608                                
L31608:
(W)     mov (8|M0)               r255.0<1>:f   r177.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L31632:
(W)     mov (16|M0)              null<1>:ud    0x2EDEDFE5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5E22F9A7:ud                             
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
