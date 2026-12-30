// Variant grf256: ocloc disasm of a throwaway compile of shaders/qwen4/hc/hc_up_mix_batch.cl with -cl-intel-256-GRF-per-thread (256 registers, different register allocation and schedule). Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r255    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r205.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.0<1>:d     r205.8<0;1,0>:ub  3:w               {A@1}
(W)     shr (1|M0)               r6.7<1>:ud    r205.8<0;1,0>:ub  2:w               {$2.dst}
        mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(W)     shl (1|M0)               r206.0<1>:d   r205.6<0;1,0>:d   5:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     24:w               {Compacted,I@5}
(W)     mul (1|M0)               acc0.0<1>:d   r6.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@5}
(W)     shl (1|M0)               r206.1<1>:d   r205.1<0;1,0>:d   3:w               {Compacted}
        mov (8|M0)               r219.0<1>:f   0.0:f                               {Compacted}
(W)     mach (1|M0)              r5.0<1>:d     r6.7<0;1,0>:d     r5.5<0;1,0>:d   
        add (8|M0)               r210.0<1>:d   r3.0<0;1,0>:d     r4.0<1;1,0>:w    {I@4}
        mov (8|M0)               r220.0<1>:f   0.0:f                               {Compacted}
(W)     add (1|M0)               r8.0<1>:d     r5.4<0;1,0>:d     -r206.1<0;1,0>:d {I@3}
(W)     mul (1|M0)               acc0.0<1>:ud  r206.1<0;1,0>:ud  r5.12<0;1,0>:uw 
        mov (8|M0)               r221.0<1>:f   0.0:f                               {Compacted}
        add3 (8|M0)              r7.0<1>:d     r5.0<0;0>:d       r206.0<0;0>:d     r210.0<1>:d      {I@3}
(W)     mach (1|M0)              r208.0<1>:ud  r206.1<0;1,0>:ud  r5.6<0;1,0>:ud  
(W)     sel (1|M0)    (lt)f0.0   r206.2<1>:ud  r8.0<0;1,0>:ud    0x8:uw              {I@4}
        mov (8|M0)               r222.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r232.0<1>:f   0.0:f                               {Compacted}
        mul (8|M0)               r9.0<1>:ud    r7.0<1;1,0>:ud    0xD4:uw              {I@3}
        mov (8|M0)               r233.0<1>:f   0.0:f                               {Compacted}
(W)     add (1|M0)               r12.0<1>:d    r206.2<0;1,0>:d   -1:w               {Compacted,I@2}
        mov (8|M0)               r234.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r235.0<1>:f   0.0:f                               {Compacted}
        add3 (8|M0)              r10.0<1>:d    r6.0<0;0>:d       r9.0<1;0>:d       208:w               {I@2}
(W)     mov (1|M0)               r206.3<1>:d   0:w                              
(W)     cmp (1|M0)    (ne)f0.1   r13.0<1>:d    r12.0<0;1,0>:d    0:w               {I@3}
(W)     sel (1|M0)    (lt)f0.0   r16.0<1>:ud   r12.0<0;1,0>:ud   0x2:uw             
(W)     sel (1|M0)    (lt)f0.0   r18.0<1>:ud   r12.0<0;1,0>:ud   0x3:uw             
        send.ugm (8|M0)          r11      r10     null:0  a0.0        0x22100B00           {ExBSO,A@5,$3} // wr:1+0, rd:1; load.ugm.d16u32.a32.bss[a0.0]
(W)     sel (1|M0)    (lt)f0.0   r20.0<1>:ud   r12.0<0;1,0>:ud   0x4:uw             
(W)     sel (1|M0)    (lt)f0.0   r22.0<1>:ud   r12.0<0;1,0>:ud   0x5:uw             
(W)     or (1|M0)                r17.0<1>:d    r206.1<0;1,0>:d   r16.0<0;1,0>:d   {Compacted,I@4}
(W)     or (1|M0)                r19.0<1>:d    r206.1<0;1,0>:d   r18.0<0;1,0>:d   {Compacted,I@4}
(W)     mov (1|M0)               r14.0<1>:d    -r13.0<0;1,0>:d                 
(W)     or (1|M0)                r21.0<1>:d    r206.1<0;1,0>:d   r20.0<0;1,0>:d   {Compacted,I@5}
(W)     sel (1|M0)    (lt)f0.0   r24.0<1>:ud   r12.0<0;1,0>:ud   0x6:uw             
(W)     or (1|M0)                r23.0<1>:d    r206.1<0;1,0>:d   r22.0<0;1,0>:d   {Compacted,I@6}
(W)     sel (1|M0)    (lt)f0.0   r26.0<1>:ud   r12.0<0;1,0>:ud   0x7:uw             
(W)     or (1|M0)                r15.0<1>:d    r14.0<0;1,0>:d    r206.1<0;1,0>:d  {Compacted,I@5}
        add (8|M0)               r207.0<1>:d   r6.0<0;1,0>:d     r9.0<1;1,0>:d    {Compacted}
(W)     or (1|M0)                r25.0<1>:d    r206.1<0;1,0>:d   r24.0<0;1,0>:d   {Compacted,I@5}
        add3 (8|M0)              r218.0<1>:d   r6.0<0;0>:d       r9.0<1;0>:d       128:w              
(W)     or (1|M0)                r27.0<1>:d    r206.1<0;1,0>:d   r26.0<0;1,0>:d   {Compacted,I@5}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@5}
(W)     mach (1|M0)              r209.0<1>:ud  r15.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r17.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r211.0<1>:ud  r17.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r19.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r212.0<1>:ud  r19.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r21.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r213.0<1>:ud  r21.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r23.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r214.0<1>:ud  r23.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r25.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r215.0<1>:ud  r25.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r27.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r216.0<1>:ud  r27.0<0;1,0>:ud   r5.6<0;1,0>:ud   {Compacted}
        mov (8|M0)               r28.0<1>:uw   r11.0<2;1,0>:uw                  {$3.dst}
        mov (8|M0)               r217.0<1>:f   r28.0<1;1,0>:hf                  {I@1}
// Ask for the lane's whole row (212 bytes from r207) before the first round, into L1. No response: a prefetch.
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     mov (8|M0)               r240.0<1>:ud  r207.0<1;1,0>:ud                 {I@1}
(W)     add (8|M0)               r241.0<1>:ud  r207.0<1;1,0>:ud  64:uw
(W)     add (8|M0)               r242.0<1>:ud  r207.0<1;1,0>:ud  128:uw
(W)     add (8|M0)               r243.0<1>:ud  r207.0<1;1,0>:ud  192:uw        {A@1}
(W)     send.ugm (8|M0)          null     r240    null:0  a0.0        0x22080700           {ExBSO,A@4,$8}
(W)     send.ugm (8|M0)          null     r241    null:0  a0.0        0x22080700           {ExBSO,A@3,$9}
(W)     send.ugm (8|M0)          null     r242    null:0  a0.0        0x22080700           {ExBSO,A@2,$10}
(W)     send.ugm (8|M0)          null     r243    null:0  a0.0        0x22080700           {ExBSO,A@1,$11}
(W)     sync.allrd                           ($8,$9,$10,$11)
L1072:
(W)     shl (1|M0)               r4.0<1>:d     r206.3<0;1,0>:d   3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     shl (1|M0)               r206.4<1>:d   r206.3<0;1,0>:d   6:w              
(W)     shl (1|M0)               r206.5<1>:d   r206.3<0;1,0>:d   5:w              
(W)     shl (1|M0)               r206.6<1>:d   r206.3<0;1,0>:d   7:w              
        add3 (8|M0)              r7.0<1>:d     r207.0<1;0>:d     r4.0<0;0>:d       192:w               {I@5}
(W)     mov (1|M0)               r206.7<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r208.1<1>:f   0xF0F0F0F:f                              
(W)     mov (1|M0)               r208.2<1>:d   8:w                              
(W)     mov (1|M0)               r211.1<1>:d   16:w                              
        send.ugm (8|M0)          r223     r7      null:0  a0.0        0x22201500           {ExBSO,A@3,$4} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     mov (1|M0)               r208.3<1>:d   0:w                              
        add (8|M0)               r226.0<1>:d   r207.0<1;1,0>:d   r206.4<0;1,0>:d  {Compacted}
L1256:
(W)     shl (1|M0)               r4.0<1>:d     r208.3<0;1,0>:d   3:w               {Compacted,I@2}
(W)     mov (1|M0)               a0.0<1>:ud    r6.2<0;1,0>:d                    {A@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r208.3<0;1,0>:ud  0x3:uw             
        sync.nop                             null                             {Compacted,$4.src}
        add3 (8|M0)              r7.0<1>:d     r218.0<1;0>:d     r206.5<0;0>:d     r4.0<0>:d        {I@3}
        add3 (8|M0)              r10.0<1>:d    r207.0<1;0>:d     r206.4<0;0>:d     r4.0<0>:d       
        add3 (8|M0)              r16.0<1>:d    r226.0<1;0>:d     r4.0<0;0>:d       32:w              
(W)     or (1|M0)                r20.0<1>:d    r206.6<0;1,0>:d   r4.0<0;1,0>:d    {Compacted}
        send.ugm (8|M0)          r8       r7      null:0  a0.0        0x22201500           {ExBSO,A@4,$5} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r14      r10     null:0  a0.0        0x22201500           {ExBSO,A@3,$6} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
        send.ugm (8|M0)          r18      r16     null:0  a0.0        0x22201500           {ExBSO,A@2,$7} // wr:1+0, rd:2; load.ugm.d32x2.a32.bss[a0.0]
(W)     add (1|M0)               r21.0<1>:d    r20.0<0;1,0>:d    r208.0<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r22.0<1>:d    r20.0<0;1,0>:d    r209.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r23.0<1>:d    r20.0<0;1,0>:d    r211.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r24.0<1>:d    r20.0<0;1,0>:d    r212.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r25.0<1>:d    r20.0<0;1,0>:d    r213.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r26.0<1>:d    r20.0<0;1,0>:d    r214.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r27.0<1>:d    r20.0<0;1,0>:d    r215.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r28.0<1>:d    r20.0<0;1,0>:d    r216.0<0;1,0>:d  {Compacted,F@3}
(W)     or (1|M0)                r29.0<1>:d    r20.0<0;1,0>:d    32:w               {Compacted}
(W)     shl (1|M0)               r30.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r31.0<1>:d    r22.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r32.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r33.0<1>:d    r24.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r34.0<1>:d    r25.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r35.0<1>:d    r26.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r36.0<1>:d    r27.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     shl (1|M0)               r37.0<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     or (1|M0)                r46.0<1>:d    r20.0<0;1,0>:d    64:w               {Compacted}
(W)     add (1|M0)               r38.0<1>:d    r29.0<0;1,0>:d    r208.0<0;1,0>:d  {Compacted,I@7}
(W)     add (1|M0)               r39.0<1>:d    r29.0<0;1,0>:d    r209.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r40.0<1>:d    r29.0<0;1,0>:d    r211.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r41.0<1>:d    r29.0<0;1,0>:d    r212.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r42.0<1>:d    r29.0<0;1,0>:d    r213.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r43.0<1>:d    r29.0<0;1,0>:d    r214.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r44.0<1>:d    r29.0<0;1,0>:d    r215.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r45.0<1>:d    r29.0<0;1,0>:d    r216.0<0;1,0>:d  {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r47.0<1>:d    r30.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r48.0<1>:d    r31.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r49.0<1>:d    r32.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r50.0<1>:d    r33.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r51.0<1>:d    r34.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r52.0<1>:d    r35.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r53.0<1>:d    r36.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r54.0<1>:d    r37.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     or (1|M0)                r71.0<1>:d    r20.0<0;1,0>:d    96:w               {Compacted}
(W)     add (1|M0)               r63.0<1>:d    r46.0<0;1,0>:d    r208.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r64.0<1>:d    r46.0<0;1,0>:d    r209.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r65.0<1>:d    r46.0<0;1,0>:d    r211.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r66.0<1>:d    r46.0<0;1,0>:d    r212.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r67.0<1>:d    r46.0<0;1,0>:d    r213.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r68.0<1>:d    r46.0<0;1,0>:d    r214.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r69.0<1>:d    r46.0<0;1,0>:d    r215.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r70.0<1>:d    r46.0<0;1,0>:d    r216.0<0;1,0>:d  {Compacted}
(W)     shl (1|M0)               r55.0<1>:d    r38.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r56.0<1>:d    r39.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r57.0<1>:d    r40.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r58.0<1>:d    r41.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r59.0<1>:d    r42.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r60.0<1>:d    r43.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r61.0<1>:d    r44.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r62.0<1>:d    r45.0<0;1,0>:d    2:w               {Compacted}
(W)     send.ugm (1|M0)          r72      r47     null:0  a0.0        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r73      r48     null:0  a0.0        0x2210C500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r76      r49     null:0  a0.0        0x2210C500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r77      r50     null:0  a0.0        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r80      r51     null:0  a0.0        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r81      r52     null:0  a0.0        0x2210C500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r84      r53     null:0  a0.0        0x2210C500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r85      r54     null:0  a0.0        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r102.0<1>:d   r71.0<0;1,0>:d    r208.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r103.0<1>:d   r71.0<0;1,0>:d    r209.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r104.0<1>:d   r71.0<0;1,0>:d    r211.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r105.0<1>:d   r71.0<0;1,0>:d    r212.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r106.0<1>:d   r71.0<0;1,0>:d    r213.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r107.0<1>:d   r71.0<0;1,0>:d    r214.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r108.0<1>:d   r71.0<0;1,0>:d    r215.0<0;1,0>:d  {Compacted}
(W)     add (1|M0)               r109.0<1>:d   r71.0<0;1,0>:d    r216.0<0;1,0>:d  {Compacted}
(W)     shl (1|M0)               r94.0<1>:d    r63.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r95.0<1>:d    r64.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r96.0<1>:d    r65.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r97.0<1>:d    r66.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r98.0<1>:d    r67.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r99.0<1>:d    r68.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r100.0<1>:d   r69.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r101.0<1>:d   r70.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r86.0<1>:d    r55.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r87.0<1>:d    r56.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r88.0<1>:d    r57.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r89.0<1>:d    r58.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r90.0<1>:d    r59.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r91.0<1>:d    r60.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r92.0<1>:d    r61.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r93.0<1>:d    r62.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r112     r86     null:0  a0.0        0x2210C500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r113     r87     null:0  a0.0        0x2210C500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r116     r88     null:0  a0.0        0x2210C500           {ExBSO,A@6,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r117     r89     null:0  a0.0        0x2210C500           {ExBSO,A@5,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r120     r90     null:0  a0.0        0x2210C500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r121     r91     null:0  a0.0        0x2210C500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r124     r92     null:0  a0.0        0x2210C500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r125     r93     null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     shl (1|M0)               r134.0<1>:d   r102.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r135.0<1>:d   r103.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r136.0<1>:d   r104.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r137.0<1>:d   r105.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r138.0<1>:d   r106.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r139.0<1>:d   r107.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r140.0<1>:d   r108.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r141.0<1>:d   r109.0<0;1,0>:d   2:w               {Compacted}
(W)     add (1|M0)               r126.0<1>:d   r94.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r127.0<1>:d   r95.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r128.0<1>:d   r96.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r129.0<1>:d   r97.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r130.0<1>:d   r98.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r131.0<1>:d   r99.0<0;1,0>:d    r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r132.0<1>:d   r100.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r133.0<1>:d   r101.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r144     r126    null:0  a0.0        0x2210C500           {ExBSO,A@7,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r145     r127    null:0  a0.0        0x2210C500           {ExBSO,A@7,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r148     r128    null:0  a0.0        0x2210C500           {ExBSO,A@6,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r149     r129    null:0  a0.0        0x2210C500           {ExBSO,A@5,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r152     r130    null:0  a0.0        0x2210C500           {ExBSO,A@4,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r153     r131    null:0  a0.0        0x2210C500           {ExBSO,A@3,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r156     r132    null:0  a0.0        0x2210C500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r157     r133    null:0  a0.0        0x2210C500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     add (1|M0)               r158.0<1>:d   r134.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r159.0<1>:d   r135.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r160.0<1>:d   r136.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r161.0<1>:d   r137.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r162.0<1>:d   r138.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r163.0<1>:d   r139.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r164.0<1>:d   r140.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     add (1|M0)               r165.0<1>:d   r141.0<0;1,0>:d   r5.7<0;1,0>:d    {Compacted}
(W)     send.ugm (1|M0)          r168     r158    null:0  a0.0        0x2210C500           {ExBSO,A@7,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r169     r159    null:0  a0.0        0x2210C500           {ExBSO,A@7,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r172     r160    null:0  a0.0        0x2210C500           {ExBSO,A@6,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r173     r161    null:0  a0.0        0x2210C500           {ExBSO,A@5,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r176     r162    null:0  a0.0        0x2210C500           {ExBSO,A@4,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r177     r163    null:0  a0.0        0x2210C500           {ExBSO,A@3,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r180     r164    null:0  a0.0        0x2210C500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r181     r165    null:0  a0.0        0x2210C500           {ExBSO,A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
        shl (8|M0)               r184.0<1>:d   r8.0<1;1,0>:d     4:w               {Compacted,$5.dst}
        shl (8|M0)               r185.0<1>:d   r8.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               r192.0<1>:d   r8.0<1;1,0>:d     808464432:d              
        shr (8|M0)               r193.0<1>:ud  r8.0<1;1,0>:ud    2:w              
        shr (8|M0)               acc0.0<1>:ud  r14.0<1;1,0>:ud   4:w               {$6.dst}
        and (8|M0)               r184.0<1>:d   r184.0<1;1,0>:d   808464432:d               {I@5}
        and (8|M0)               r185.0<1>:d   r185.0<1;1,0>:d   808464432:d               {I@5}
        shl (8|M0)               r196.0<1>:d   r9.0<1;1,0>:d     4:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r18.0<1;1,0>:ud   4:w               {$7.dst}
        and (8|M0)               r193.0<1>:d   r193.0<1;1,0>:d   808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r184.0<1>:ud  r14.0<1;0>:ud     r208.1<0;0>:ud    r184.0<1>:ud     {A@1} // s0&s1|s2
        bfn.0xF8 (8|M0)          r185.0<1>:ud  r18.0<1;0>:ud     r208.1<0;0>:ud    r185.0<1>:ud     {I@5} // s0&s1|s2
        bfn.0xF8 (8|M0)          r192.0<1>:ud  acc0.0<1;0>:ud    r208.1<0;0>:ud    r192.0<1>:ud     // s0&s1|s2
        shl (8|M0)               r4.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted}
        and (8|M0)               r196.0<1>:d   r196.0<1;1,0>:d   808464432:d               {I@7}
        add (8|M0)               r186.0<1>:d   r184.0<1;1,0>:d   1616928864:d               {I@5}
        add (8|M0)               r198.0<1>:d   r185.0<1;1,0>:d   1616928864:d               {I@5}
        bfn.0xF8 (8|M0)          r193.0<1>:ud  acc2.0<1;0>:ud    r208.1<0;0>:ud    r193.0<1>:ud     // s0&s1|s2
        add (8|M0)               r10.0<1>:d    r192.0<1;1,0>:d   1616928864:d               {I@6}
        and (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     808464432:d               {I@6}
        xor (8|M0)               r197.0<2>:b   r186.0<4;1,0>:b   -128:w               {I@5}
        xor (8|M0)               r203.0<2>:b   r186.1<4;1,0>:b   -128:w              
        xor (8|M0)               r5.0<2>:b     r198.0<4;1,0>:b   -128:w               {I@6}
        bfn.0xF8 (8|M0)          r196.0<1>:ud  r15.0<1;0>:ud     r208.1<0;0>:ud    r196.0<1>:ud     // s0&s1|s2
        xor (8|M0)               r12.0<2>:b    r186.2<4;1,0>:b   -128:w              
        mov (8|M0)               r204.0<4>:ub  r197.0<2;1,0>:ub                 {I@5}
        mov (8|M0)               r27.0<4>:ub   r203.0<2;1,0>:ub                 {I@5}
        xor (8|M0)               r28.0<2>:b    r198.1<4;1,0>:b   -128:w              
        add (8|M0)               r31.0<1>:d    r193.0<1;1,0>:d   1616928864:d              
        xor (8|M0)               r30.0<2>:b    r10.0<4;1,0>:b    -128:w              
        mov (8|M0)               r26.0<1>:f    r204.0<4;1,0>:b                  {I@5}
        mov (8|M0)               r29.0<4>:ub   r5.0<2;1,0>:ub                  
        xor (8|M0)               r33.0<2>:b    r186.3<4;1,0>:b   -128:w              
        bfn.0xF8 (8|M0)          r4.0<1>:ud    r19.0<1;0>:ud     r208.1<0;0>:ud    r4.0<1>:ud       // s0&s1|s2
        add (8|M0)               r196.0<1>:d   r196.0<1;1,0>:d   1616928864:d              
        mov (8|M0)               r39.0<4>:ub   r12.0<2;1,0>:ub                 
        mov (8|M0)               r38.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r72.0<0>:f       {Compacted,F@2}
        mad (8|M0)               acc1.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r73.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r76.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r77.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               acc4.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r80.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               acc5.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r81.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc6.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r84.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc7.0<1>:f   r206.7<0;0>:f     r26.0<1;0>:f      r85.0<0>:f       {Compacted,$15.dst}
        and (8|M0)               r88.0<1>:d    r9.0<1;1,0>:d     808464432:d               {$2.src}
        shr (8|M0)               r92.0<1>:ud   r9.0<1;1,0>:ud    2:w               {$6.src}
        shr (8|M0)               r70.0<1>:ud   r15.0<1;1,0>:ud   4:w              
        xor (8|M0)               r47.0<2>:b    r198.2<4;1,0>:b   -128:w              
        xor (8|M0)               r89.0<2>:b    r10.1<4;1,0>:b    -128:w               {$3.src}
        mov (8|M0)               r67.0<4>:ub   r28.0<2;1,0>:ub                 
        xor (8|M0)               r93.0<2>:b    r31.0<4;1,0>:b    -128:w               {$7.src}
        mov (8|M0)               r90.0<4>:ub   r30.0<2;1,0>:ub                  {$4.src}
        mov (8|M0)               r66.0<1>:f    r29.0<4;1,0>:b                  
        mov (8|M0)               r103.0<4>:ub  r33.0<2;1,0>:ub                 
        add (8|M0)               r4.0<1>:d     r4.0<1;1,0>:d     1616928864:d              
        mov (8|M0)               r187.0<1>:d   r196.0<1;1,0>:d                 
        xor (8|M0)               r94.0<2>:b    r196.0<4;1,0>:b   -128:w              
        mov (8|M0)               r102.0<1>:f   r39.0<4;1,0>:b                  
        mad (8|M0)               r95.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r72.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r104.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r73.1<0>:f       {Compacted}
        mad (8|M0)               r105.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r76.1<0>:f       {Compacted}
        mad (8|M0)               r106.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r77.1<0>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   acc4.0<1;0>:f     r38.0<1;0>:f      r80.1<0>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   acc5.0<1;0>:f     r38.0<1;0>:f      r81.1<0>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   acc6.0<1;0>:f     r38.0<1;0>:f      r84.1<0>:f       {Compacted}
        mad (8|M0)               r110.0<1>:f   acc7.0<1;0>:f     r38.0<1;0>:f      r85.1<0>:f       {Compacted}
        shr (8|M0)               r146.0<1>:ud  r19.0<1;1,0>:ud   4:w              
        xor (8|M0)               r111.0<2>:b   r198.3<4;1,0>:b   -128:w              
        xor (8|M0)               r139.0<2>:b   r10.2<4;1,0>:b    -128:w              
        xor (8|M0)               r147.0<2>:b   r31.1<4;1,0>:b    -128:w              
        and (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    808464432:d              
        bfn.0xF8 (8|M0)          r88.0<1>:ud   r70.0<1;0>:ud     r208.1<0;0>:ud    r88.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r131.0<4>:ub  r47.0<2;1,0>:ub                  {$13.src}
        mov (8|M0)               r143.0<4>:ub  r89.0<2;1,0>:ub                 
        mov (8|M0)               r130.0<1>:f   r67.0<4;1,0>:b                   {$12.src}
        mov (8|M0)               r150.0<4>:ub  r93.0<2;1,0>:ub                 
        mov (8|M0)               r142.0<1>:f   r90.0<4;1,0>:b                  
        mad (8|M0)               acc0.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r112.0<0>:f      {Compacted,$0.dst}
        mad (8|M0)               acc1.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r113.0<0>:f      {Compacted,$1.dst}
        mad (8|M0)               acc2.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r116.0<0>:f      {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r117.0<0>:f      {Compacted,$3.dst}
        mad (8|M0)               acc4.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r120.0<0>:f      {Compacted,$4.dst}
        mad (8|M0)               acc5.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r121.0<0>:f      {Compacted,$5.dst}
        mad (8|M0)               acc6.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r124.0<0>:f      {Compacted,$6.dst}
        mad (8|M0)               acc7.0<1>:f   r206.7<0;0>:f     r66.0<1;0>:f      r125.0<0>:f      {Compacted,$7.dst}
        mov (8|M0)               r158.0<1>:f   r103.0<4;1,0>:b                  {$0.src}
        mov (8|M0)               r199.0<1>:d   r4.0<1;1,0>:d                   
        xor (8|M0)               r167.0<2>:b   r4.0<4;1,0>:b     -128:w              
        xor (8|M0)               r151.0<2>:b   r187.1<4;1,0>:b   -128:w              
        mov (8|M0)               r159.0<4>:ub  r94.0<2;1,0>:ub                  {$1.src}
        mad (8|M0)               r154.0<1>:f   r95.0<1;0>:f      r102.0<1;0>:f     r72.2<0>:f       {Compacted}
        mad (8|M0)               r160.0<1>:f   r104.0<1;0>:f     r102.0<1;0>:f     r73.2<0>:f       {Compacted,$2.src}
        mad (8|M0)               r161.0<1>:f   r105.0<1;0>:f     r102.0<1;0>:f     r76.2<0>:f       {Compacted,$3.src}
        mad (8|M0)               r162.0<1>:f   r106.0<1;0>:f     r102.0<1;0>:f     r77.2<0>:f       {Compacted,$4.src}
        mad (8|M0)               r163.0<1>:f   r107.0<1;0>:f     r102.0<1;0>:f     r80.2<0>:f       {Compacted,$5.src}
        mad (8|M0)               r164.0<1>:f   r108.0<1;0>:f     r102.0<1;0>:f     r81.2<0>:f       {Compacted,$6.src}
        mad (8|M0)               r165.0<1>:f   r109.0<1;0>:f     r102.0<1;0>:f     r84.2<0>:f       {Compacted,$7.src}
        mad (8|M0)               r166.0<1>:f   r110.0<1;0>:f     r102.0<1;0>:f     r85.2<0>:f       {Compacted}
        xor (8|M0)               r189.0<2>:b   r10.3<4;1,0>:b    -128:w              
        xor (8|M0)               r2.0<2>:b     r31.2<4;1,0>:b    -128:w              
        mov (8|M0)               r175.0<4>:ub  r111.0<2;1,0>:ub                
        mov (8|M0)               r195.0<4>:ub  r139.0<2;1,0>:ub                
        bfn.0xF8 (8|M0)          r92.0<1>:ud   r146.0<1;0>:ud    r208.1<0;0>:ud    r92.0<1>:ud      // s0&s1|s2
        add (8|M0)               r88.0<1>:d    r88.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r174.0<1>:f   r131.0<4;1,0>:b                 
        mov (8|M0)               r194.0<1>:f   r143.0<4;1,0>:b                 
        mov (8|M0)               r3.0<1>:f     r150.0<4;1,0>:b                  {I@7}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r130.0<1;0>:f     r112.1<0>:f      {Compacted}
        mov (8|M0)               r4.0<4>:ub    r147.0<2;1,0>:ub                
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r130.0<1;0>:f     r113.1<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r130.0<1;0>:f     r116.1<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r130.0<1;0>:f     r117.1<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   acc4.0<1;0>:f     r130.0<1;0>:f     r120.1<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   acc5.0<1;0>:f     r130.0<1;0>:f     r121.1<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   acc6.0<1;0>:f     r130.0<1;0>:f     r124.1<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   acc7.0<1;0>:f     r130.0<1;0>:f     r125.1<0>:f      {Compacted}
        mad (8|M0)               r190.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r144.0<0>:f      {Compacted}
        mad (8|M0)               r196.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r145.0<0>:f      {Compacted,$9.dst}
        mad (8|M0)               r197.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r148.0<0>:f      {Compacted,$10.dst}
        mad (8|M0)               r200.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r149.0<0>:f      {Compacted,$11.dst}
        mad (8|M0)               r201.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r152.0<0>:f      {Compacted,$12.dst}
        mad (8|M0)               r202.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r153.0<0>:f      {Compacted,$13.dst}
        mad (8|M0)               r203.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r156.0<0>:f      {Compacted,$14.dst}
        mad (8|M0)               r204.0<1>:f   r206.7<0;0>:f     r142.0<1;0>:f     r157.0<0>:f      {Compacted,$15.dst}
        xor (8|M0)               r7.0<2>:b     r187.2<4;1,0>:b   -128:w              
        mov (8|M0)               r27.0<4>:ub   r151.0<2;1,0>:ub                 {I@7}
        mov (8|M0)               r26.0<1>:f    r159.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r8.0<1>:f     r154.0<1;0>:f     r158.0<1;0>:f     r72.3<0>:f       {Compacted}
        mad (8|M0)               r28.0<1>:f    r160.0<1;0>:f     r158.0<1;0>:f     r73.3<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r161.0<1;0>:f     r158.0<1;0>:f     r76.3<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r162.0<1;0>:f     r158.0<1;0>:f     r77.3<0>:f       {Compacted}
        mad (8|M0)               r33.0<1>:f    r163.0<1;0>:f     r158.0<1;0>:f     r80.3<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r164.0<1;0>:f     r158.0<1;0>:f     r81.3<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r165.0<1;0>:f     r158.0<1;0>:f     r84.3<0>:f       {Compacted}
        mad (8|M0)               r36.0<1>:f    r166.0<1;0>:f     r158.0<1;0>:f     r85.3<0>:f       {Compacted}
(W)     shl (1|M0)               r5.0<1>:d     r208.3<0;1,0>:d   2:w               {Compacted}
        xor (8|M0)               r79.0<2>:b    r31.3<4;1,0>:b    -128:w              
        xor (8|M0)               r37.0<2>:b    r199.1<4;1,0>:b   -128:w              
        mov (8|M0)               r43.0<4>:ub   r167.0<2;1,0>:ub                
        mov (8|M0)               r67.0<4>:ub   r189.0<2;1,0>:ub                
        mov (8|M0)               r91.0<4>:ub   r2.0<2;1,0>:ub                  
        mov (8|M0)               r42.0<1>:f    r175.0<4;1,0>:b                 
        mov (8|M0)               r66.0<1>:f    r195.0<4;1,0>:b                 
        add (8|M0)               r92.0<1>:d    r92.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r11.0<1>:d    r88.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r51.0<2>:b    r88.0<4;1,0>:b    -128:w              
        mad (8|M0)               r38.0<1>:f    acc0.0<1;0>:f     r174.0<1;0>:f     r112.2<0>:f      {Compacted}
        mov (8|M0)               r90.0<1>:f    r4.0<4;1,0>:b                   
        mad (8|M0)               r44.0<1>:f    acc1.0<1;0>:f     r174.0<1;0>:f     r113.2<0>:f      {Compacted}
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r174.0<1;0>:f     r116.2<0>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    acc3.0<1;0>:f     r174.0<1;0>:f     r117.2<0>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    acc4.0<1;0>:f     r174.0<1;0>:f     r120.2<0>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    acc5.0<1;0>:f     r174.0<1;0>:f     r121.2<0>:f      {Compacted}
        mad (8|M0)               r49.0<1>:f    acc6.0<1;0>:f     r174.0<1;0>:f     r124.2<0>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    acc7.0<1;0>:f     r174.0<1;0>:f     r125.2<0>:f      {Compacted}
        mad (8|M0)               r52.0<1>:f    r190.0<1;0>:f     r194.0<1;0>:f     r144.1<0>:f      {Compacted}
        mad (8|M0)               r82.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r168.0<0>:f      {Compacted,$0.dst}
        mad (8|M0)               r68.0<1>:f    r196.0<1;0>:f     r194.0<1;0>:f     r145.1<0>:f      {Compacted}
        mad (8|M0)               r69.0<1>:f    r197.0<1;0>:f     r194.0<1;0>:f     r148.1<0>:f      {Compacted}
        mad (8|M0)               r70.0<1>:f    r200.0<1;0>:f     r194.0<1;0>:f     r149.1<0>:f      {Compacted}
        mad (8|M0)               r71.0<1>:f    r201.0<1;0>:f     r194.0<1;0>:f     r152.1<0>:f      {Compacted}
        mad (8|M0)               r74.0<1>:f    r202.0<1;0>:f     r194.0<1;0>:f     r153.1<0>:f      {Compacted}
        mad (8|M0)               r75.0<1>:f    r203.0<1;0>:f     r194.0<1;0>:f     r156.1<0>:f      {Compacted}
        mad (8|M0)               r78.0<1>:f    r204.0<1;0>:f     r194.0<1;0>:f     r157.1<0>:f      {Compacted}
        mad (8|M0)               r93.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r169.0<0>:f      {Compacted,$1.dst}
        mad (8|M0)               r94.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r172.0<0>:f      {Compacted,$2.dst}
        mad (8|M0)               r95.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r173.0<0>:f      {Compacted,$3.dst}
        mad (8|M0)               r96.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r176.0<0>:f      {Compacted,$4.dst}
        mad (8|M0)               r97.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r177.0<0>:f      {Compacted,$5.dst}
        mad (8|M0)               r98.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r180.0<0>:f      {Compacted,$6.dst}
        mad (8|M0)               r99.0<1>:f    r206.7<0;0>:f     r3.0<1;0>:f       r181.0<0>:f      {Compacted,$7.dst}
        xor (8|M0)               r101.0<2>:b   r187.3<4;1,0>:b   -128:w              
        mov (8|M0)               r123.0<4>:ub  r7.0<2;1,0>:ub                  
        mov (8|M0)               r122.0<1>:f   r27.0<4;1,0>:b                  
        mad (8|M0)               r102.0<1>:f   r8.0<1;0>:f       r26.0<1;0>:f      r72.4<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r28.0<1;0>:f      r26.0<1;0>:f      r73.4<0>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r29.0<1;0>:f      r26.0<1;0>:f      r76.4<0>:f       {Compacted}
        mad (8|M0)               r128.0<1>:f   r30.0<1;0>:f      r26.0<1;0>:f      r77.4<0>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   r33.0<1;0>:f      r26.0<1;0>:f      r80.4<0>:f       {Compacted}
        mad (8|M0)               r130.0<1>:f   r34.0<1;0>:f      r26.0<1;0>:f      r81.4<0>:f       {Compacted}
        mad (8|M0)               r131.0<1>:f   r35.0<1;0>:f      r26.0<1;0>:f      r84.4<0>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   r36.0<1;0>:f      r26.0<1;0>:f      r85.4<0>:f       {Compacted}
        xor (8|M0)               r133.0<2>:b   r199.2<4;1,0>:b   -128:w              
(W)     and (1|M0)               r100.0<1>:d   r5.0<0;1,0>:d     8:w               {Compacted}
        mov (8|M0)               r139.0<4>:ub  r37.0<2;1,0>:ub                  {I@7}
        mov (8|M0)               r138.0<1>:f   r43.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r162.0<1>:f   r67.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r186.0<1>:f   r91.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r32.0<1>:d    r92.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r175.0<2>:b   r92.0<4;1,0>:b    -128:w              
        xor (8|M0)               r151.0<2>:b   r11.1<4;1,0>:b    -128:w               {I@7}
        mov (8|M0)               r163.0<4>:ub  r51.0<2;1,0>:ub                  {I@7}
        mad (8|M0)               acc1.0<1>:f   r38.0<1;0>:f      r42.0<1;0>:f      r112.3<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r44.0<1;0>:f      r42.0<1;0>:f      r113.3<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r45.0<1;0>:f      r42.0<1;0>:f      r116.3<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r46.0<1;0>:f      r42.0<1;0>:f      r117.3<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r47.0<1;0>:f      r42.0<1;0>:f      r120.3<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r48.0<1;0>:f      r42.0<1;0>:f      r121.3<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r49.0<1;0>:f      r42.0<1;0>:f      r124.3<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.0<1;0>:f      r42.0<1;0>:f      r125.3<0>:f      {Compacted}
        mad (8|M0)               r154.0<1>:f   r52.0<1;0>:f      r66.0<1;0>:f      r144.2<0>:f      {Compacted}
        mov (8|M0)               r187.0<4>:ub  r79.0<2;1,0>:ub                 
        mad (8|M0)               r178.0<1>:f   r82.0<1;0>:f      r90.0<1;0>:f      r168.1<0>:f      {Compacted}
        mad (8|M0)               r164.0<1>:f   r68.0<1;0>:f      r66.0<1;0>:f      r145.2<0>:f      {Compacted}
        mad (8|M0)               r165.0<1>:f   r69.0<1;0>:f      r66.0<1;0>:f      r148.2<0>:f      {Compacted}
        mad (8|M0)               r166.0<1>:f   r70.0<1;0>:f      r66.0<1;0>:f      r149.2<0>:f      {Compacted}
        mad (8|M0)               r167.0<1>:f   r71.0<1;0>:f      r66.0<1;0>:f      r152.2<0>:f      {Compacted}
        mad (8|M0)               r170.0<1>:f   r74.0<1;0>:f      r66.0<1;0>:f      r153.2<0>:f      {Compacted}
        mad (8|M0)               r171.0<1>:f   r75.0<1;0>:f      r66.0<1;0>:f      r156.2<0>:f      {Compacted}
        mad (8|M0)               r174.0<1>:f   r78.0<1;0>:f      r66.0<1;0>:f      r157.2<0>:f      {Compacted}
        mad (8|M0)               r188.0<1>:f   r93.0<1;0>:f      r90.0<1;0>:f      r169.1<0>:f      {Compacted}
        mad (8|M0)               r189.0<1>:f   r94.0<1;0>:f      r90.0<1;0>:f      r172.1<0>:f      {Compacted}
        mad (8|M0)               r190.0<1>:f   r95.0<1;0>:f      r90.0<1;0>:f      r173.1<0>:f      {Compacted}
        mad (8|M0)               r191.0<1>:f   r96.0<1;0>:f      r90.0<1;0>:f      r176.1<0>:f      {Compacted}
        mad (8|M0)               r192.0<1>:f   r97.0<1;0>:f      r90.0<1;0>:f      r177.1<0>:f      {Compacted}
        mad (8|M0)               r193.0<1>:f   r98.0<1;0>:f      r90.0<1;0>:f      r180.1<0>:f      {Compacted}
        mad (8|M0)               r194.0<1>:f   r99.0<1;0>:f      r90.0<1;0>:f      r181.1<0>:f      {Compacted}
        mov (8|M0)               r203.0<4>:ub  r101.0<2;1,0>:ub                 {I@7}
        mov (8|M0)               r202.0<1>:f   r123.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r196.0<1>:f   r102.0<1;0>:f     r122.0<1;0>:f     r72.5<0>:f       {Compacted}
        mad (8|M0)               r204.0<1>:f   r126.0<1;0>:f     r122.0<1;0>:f     r73.5<0>:f       {Compacted}
        mad (8|M0)               r2.0<1>:f     r127.0<1;0>:f     r122.0<1;0>:f     r76.5<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r128.0<1;0>:f     r122.0<1;0>:f     r77.5<0>:f       {Compacted}
        mad (8|M0)               r4.0<1>:f     r129.0<1;0>:f     r122.0<1;0>:f     r80.5<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r130.0<1;0>:f     r122.0<1;0>:f     r81.5<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r131.0<1;0>:f     r122.0<1;0>:f     r84.5<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r132.0<1;0>:f     r122.0<1;0>:f     r85.5<0>:f       {Compacted}
        xor (8|M0)               r15.0<2>:b    r199.3<4;1,0>:b   -128:w              
(W)     bfn.0xF8 (1|M0)          r16.0<1>:ud   r5.0<0;0>:ud      r208.2<0;0>:ud    r211.1<0>:ud     // s0&s1|s2
        xor (8|M0)               r43.0<2>:b    r11.2<4;1,0>:b    -128:w              
        mov (8|M0)               r35.0<4>:ub   r133.0<2;1,0>:ub                
        shr (8|M0)               r195.0<1>:ud  r223.0<1;1,0>:ud  r100.0<0;1,0>:d  {$4.dst}
        mov (8|M0)               r34.0<1>:f    r139.0<4;1,0>:b                 
        mov (8|M0)               r91.0<4>:ub   r175.0<2;1,0>:ub                 {I@7}
        mov (8|M0)               r67.0<4>:ub   r151.0<2;1,0>:ub                 {I@7}
        xor (8|M0)               r79.0<2>:b    r32.1<4;1,0>:b    -128:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r138.0<1;0>:f     r112.4<0>:f      {Compacted}
        mad (8|M0)               r36.0<1>:f    acc2.0<1;0>:f     r138.0<1;0>:f     r113.4<0>:f      {Compacted}
        mad (8|M0)               r37.0<1>:f    acc3.0<1;0>:f     r138.0<1;0>:f     r116.4<0>:f      {Compacted}
        mad (8|M0)               r38.0<1>:f    acc4.0<1;0>:f     r138.0<1;0>:f     r117.4<0>:f      {Compacted}
        mad (8|M0)               r39.0<1>:f    acc5.0<1;0>:f     r138.0<1;0>:f     r120.4<0>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    acc6.0<1;0>:f     r138.0<1;0>:f     r121.4<0>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    acc7.0<1;0>:f     r138.0<1;0>:f     r124.4<0>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     r138.0<1;0>:f     r125.4<0>:f      {Compacted}
        mov (8|M0)               r66.0<1>:f    r163.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r44.0<1>:f    r154.0<1;0>:f     r162.0<1;0>:f     r144.3<0>:f      {Compacted}
        mov (8|M0)               r90.0<1>:f    r187.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r82.0<1>:f    r178.0<1;0>:f     r186.0<1;0>:f     r168.2<0>:f      {Compacted}
        mad (8|M0)               r68.0<1>:f    r164.0<1;0>:f     r162.0<1;0>:f     r145.3<0>:f      {Compacted}
        mad (8|M0)               r69.0<1>:f    r165.0<1;0>:f     r162.0<1;0>:f     r148.3<0>:f      {Compacted}
        mad (8|M0)               r70.0<1>:f    r166.0<1;0>:f     r162.0<1;0>:f     r149.3<0>:f      {Compacted}
        mad (8|M0)               r71.0<1>:f    r167.0<1;0>:f     r162.0<1;0>:f     r152.3<0>:f      {Compacted}
        mad (8|M0)               r74.0<1>:f    r170.0<1;0>:f     r162.0<1;0>:f     r153.3<0>:f      {Compacted}
        mad (8|M0)               r75.0<1>:f    r171.0<1;0>:f     r162.0<1;0>:f     r156.3<0>:f      {Compacted}
        mad (8|M0)               r78.0<1>:f    r174.0<1;0>:f     r162.0<1;0>:f     r157.3<0>:f      {Compacted}
        mad (8|M0)               r92.0<1>:f    r188.0<1;0>:f     r186.0<1;0>:f     r169.2<0>:f      {Compacted}
        mad (8|M0)               r93.0<1>:f    r189.0<1;0>:f     r186.0<1;0>:f     r172.2<0>:f      {Compacted}
        mad (8|M0)               r94.0<1>:f    r190.0<1;0>:f     r186.0<1;0>:f     r173.2<0>:f      {Compacted}
        mad (8|M0)               r95.0<1>:f    r191.0<1;0>:f     r186.0<1;0>:f     r176.2<0>:f      {Compacted}
        mad (8|M0)               r96.0<1>:f    r192.0<1;0>:f     r186.0<1;0>:f     r177.2<0>:f      {Compacted}
        mad (8|M0)               r97.0<1>:f    r193.0<1;0>:f     r186.0<1;0>:f     r180.2<0>:f      {Compacted}
        mad (8|M0)               r98.0<1>:f    r194.0<1;0>:f     r186.0<1;0>:f     r181.2<0>:f      {Compacted}
        mov (8|M0)               r122.0<1>:f   r203.0<4;1,0>:b                  {I@7}
        mad (8|M0)               r101.0<1>:f   r196.0<1;0>:f     r202.0<1;0>:f     r72.6<0>:f       {Compacted}
        mad (8|M0)               r126.0<1>:f   r204.0<1;0>:f     r202.0<1;0>:f     r73.6<0>:f       {Compacted}
        mad (8|M0)               r127.0<1>:f   r2.0<1;0>:f       r202.0<1;0>:f     r76.6<0>:f       {Compacted}
        mad (8|M0)               r128.0<1>:f   r3.0<1;0>:f       r202.0<1;0>:f     r77.6<0>:f       {Compacted}
        mad (8|M0)               r129.0<1>:f   r4.0<1;0>:f       r202.0<1;0>:f     r80.6<0>:f       {Compacted}
        mad (8|M0)               r130.0<1>:f   r12.0<1;0>:f      r202.0<1;0>:f     r81.6<0>:f       {Compacted}
        mad (8|M0)               r131.0<1>:f   r13.0<1;0>:f      r202.0<1;0>:f     r84.6<0>:f       {Compacted}
        mad (8|M0)               r132.0<1>:f   r14.0<1;0>:f      r202.0<1;0>:f     r85.6<0>:f       {Compacted}
        shr (8|M0)               r133.0<1>:ud  r223.0<1;1,0>:ud  r16.0<0;1,0>:d   {I@7}
        mov (8|M0)               r139.0<4>:ub  r15.0<2;1,0>:ub                 
        xor (8|M0)               r175.0<2>:b   r32.2<4;1,0>:b    -128:w              
        xor (8|M0)               r151.0<2>:b   r11.3<4;1,0>:b    -128:w              
        mov (8|M0)               r99.0<1>:f    r195.0<4;1,0>:b                  {I@7}
        mov (8|M0)               r138.0<1>:f   r35.0<4;1,0>:b                  
        mov (8|M0)               r163.0<4>:ub  r43.0<2;1,0>:ub                 
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r34.0<1;0>:f      r112.5<0>:f      {Compacted}
        mov (8|M0)               r187.0<4>:ub  r79.0<2;1,0>:ub                  {I@6}
        mad (8|M0)               acc2.0<1>:f   r36.0<1;0>:f      r34.0<1;0>:f      r113.5<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r37.0<1;0>:f      r34.0<1;0>:f      r116.5<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r38.0<1;0>:f      r34.0<1;0>:f      r117.5<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r39.0<1;0>:f      r34.0<1;0>:f      r120.5<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r40.0<1;0>:f      r34.0<1;0>:f      r121.5<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r41.0<1;0>:f      r34.0<1;0>:f      r124.5<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r42.0<1;0>:f      r34.0<1;0>:f      r125.5<0>:f      {Compacted}
        mov (8|M0)               r162.0<1>:f   r67.0<4;1,0>:b                  
        mad (8|M0)               r154.0<1>:f   r44.0<1;0>:f      r66.0<1;0>:f      r144.4<0>:f      {Compacted}
        mov (8|M0)               r186.0<1>:f   r91.0<4;1,0>:b                  
        mad (8|M0)               r178.0<1>:f   r82.0<1;0>:f      r90.0<1;0>:f      r168.3<0>:f      {Compacted}
        mad (8|M0)               r164.0<1>:f   r68.0<1;0>:f      r66.0<1;0>:f      r145.4<0>:f      {Compacted}
        mad (8|M0)               r165.0<1>:f   r69.0<1;0>:f      r66.0<1;0>:f      r148.4<0>:f      {Compacted}
        mad (8|M0)               r166.0<1>:f   r70.0<1;0>:f      r66.0<1;0>:f      r149.4<0>:f      {Compacted}
        mad (8|M0)               r167.0<1>:f   r71.0<1;0>:f      r66.0<1;0>:f      r152.4<0>:f      {Compacted}
        mad (8|M0)               r170.0<1>:f   r74.0<1;0>:f      r66.0<1;0>:f      r153.4<0>:f      {Compacted}
        mad (8|M0)               r171.0<1>:f   r75.0<1;0>:f      r66.0<1;0>:f      r156.4<0>:f      {Compacted}
        mad (8|M0)               r174.0<1>:f   r78.0<1;0>:f      r66.0<1;0>:f      r157.4<0>:f      {Compacted}
        mad (8|M0)               r188.0<1>:f   r92.0<1;0>:f      r90.0<1;0>:f      r169.3<0>:f      {Compacted}
        mad (8|M0)               r189.0<1>:f   r93.0<1;0>:f      r90.0<1;0>:f      r172.3<0>:f      {Compacted}
        mad (8|M0)               r190.0<1>:f   r94.0<1;0>:f      r90.0<1;0>:f      r173.3<0>:f      {Compacted}
        mad (8|M0)               r191.0<1>:f   r95.0<1;0>:f      r90.0<1;0>:f      r176.3<0>:f      {Compacted}
        mad (8|M0)               r192.0<1>:f   r96.0<1;0>:f      r90.0<1;0>:f      r177.3<0>:f      {Compacted}
        mad (8|M0)               r193.0<1>:f   r97.0<1;0>:f      r90.0<1;0>:f      r180.3<0>:f      {Compacted}
        mad (8|M0)               r194.0<1>:f   r98.0<1;0>:f      r90.0<1;0>:f      r181.3<0>:f      {Compacted}
        mad (8|M0)               r200.0<1>:f   r101.0<1;0>:f     r122.0<1;0>:f     r72.7<0>:f       {Compacted}
        mad (8|M0)               r201.0<1>:f   r126.0<1;0>:f     r122.0<1;0>:f     r73.7<0>:f       {Compacted}
        mad (8|M0)               r204.0<1>:f   r127.0<1;0>:f     r122.0<1;0>:f     r76.7<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r128.0<1;0>:f     r122.0<1;0>:f     r77.7<0>:f       {Compacted}
        mad (8|M0)               r9.0<1>:f     r129.0<1;0>:f     r122.0<1;0>:f     r80.7<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r130.0<1;0>:f     r122.0<1;0>:f     r81.7<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r131.0<1;0>:f     r122.0<1;0>:f     r84.7<0>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r132.0<1;0>:f     r122.0<1;0>:f     r85.7<0>:f       {Compacted}
        mov (8|M0)               r18.0<1>:f    r133.0<4;1,0>:b                  {I@6}
        shr (8|M0)               r43.0<1>:ud   r224.0<1;1,0>:ud  r100.0<0;1,0>:d 
        mul (8|M0)               r195.0<1>:f   r217.0<1;1,0>:f   r99.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r34.0<1>:f    r139.0<4;1,0>:b                  {I@6}
        mov (8|M0)               r67.0<4>:ub   r151.0<2;1,0>:ub                 {I@4}
        mad (8|M0)               r19.0<1>:f    acc1.0<1;0>:f     r138.0<1;0>:f     r112.6<0>:f      {Compacted}
        mov (8|M0)               r91.0<4>:ub   r175.0<2;1,0>:ub                
        mad (8|M0)               r36.0<1>:f    acc2.0<1;0>:f     r138.0<1;0>:f     r113.6<0>:f      {Compacted}
        mad (8|M0)               r37.0<1>:f    acc3.0<1;0>:f     r138.0<1;0>:f     r116.6<0>:f      {Compacted}
        mad (8|M0)               r38.0<1>:f    acc4.0<1;0>:f     r138.0<1;0>:f     r117.6<0>:f      {Compacted}
        mad (8|M0)               r39.0<1>:f    acc5.0<1;0>:f     r138.0<1;0>:f     r120.6<0>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    acc6.0<1;0>:f     r138.0<1;0>:f     r121.6<0>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    acc7.0<1;0>:f     r138.0<1;0>:f     r124.6<0>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    acc0.0<1;0>:f     r138.0<1;0>:f     r125.6<0>:f      {Compacted}
        mov (8|M0)               r66.0<1>:f    r163.0<4;1,0>:b                  {I@5}
        xor (8|M0)               r75.0<2>:b    r32.3<4;1,0>:b    -128:w              
        mad (8|M0)               r44.0<1>:f    r154.0<1;0>:f     r162.0<1;0>:f     r144.5<0>:f      {Compacted}
        mov (8|M0)               r90.0<1>:f    r187.0<4;1,0>:b                  {I@5}
        mad (8|M0)               r76.0<1>:f    r178.0<1;0>:f     r186.0<1;0>:f     r168.4<0>:f      {Compacted}
        mad (8|M0)               r68.0<1>:f    r164.0<1;0>:f     r162.0<1;0>:f     r145.5<0>:f      {Compacted}
        mad (8|M0)               r69.0<1>:f    r165.0<1;0>:f     r162.0<1;0>:f     r148.5<0>:f      {Compacted}
        mad (8|M0)               r70.0<1>:f    r166.0<1;0>:f     r162.0<1;0>:f     r149.5<0>:f      {Compacted}
        mad (8|M0)               r71.0<1>:f    r167.0<1;0>:f     r162.0<1;0>:f     r152.5<0>:f      {Compacted}
        mad (8|M0)               r72.0<1>:f    r170.0<1;0>:f     r162.0<1;0>:f     r153.5<0>:f      {Compacted}
        mad (8|M0)               r73.0<1>:f    r171.0<1;0>:f     r162.0<1;0>:f     r156.5<0>:f      {Compacted}
        mad (8|M0)               r74.0<1>:f    r174.0<1;0>:f     r162.0<1;0>:f     r157.5<0>:f      {Compacted}
        mad (8|M0)               r92.0<1>:f    r188.0<1;0>:f     r186.0<1;0>:f     r169.4<0>:f      {Compacted}
        mad (8|M0)               r93.0<1>:f    r189.0<1;0>:f     r186.0<1;0>:f     r172.4<0>:f      {Compacted}
        mad (8|M0)               r94.0<1>:f    r190.0<1;0>:f     r186.0<1;0>:f     r173.4<0>:f      {Compacted}
        mad (8|M0)               r95.0<1>:f    r191.0<1;0>:f     r186.0<1;0>:f     r176.4<0>:f      {Compacted}
        mad (8|M0)               r96.0<1>:f    r192.0<1;0>:f     r186.0<1;0>:f     r177.4<0>:f      {Compacted}
        mad (8|M0)               r97.0<1>:f    r193.0<1;0>:f     r186.0<1;0>:f     r180.4<0>:f      {Compacted}
        mad (8|M0)               r98.0<1>:f    r194.0<1;0>:f     r186.0<1;0>:f     r181.4<0>:f      {Compacted}
        mul (8|M0)               r110.0<1>:f   r217.0<1;1,0>:f   r18.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r126.0<1>:f   r43.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r99.0<1>:f    r235.0<1;0>:f     r200.0<1;0>:f     r195.0<1>:f      {Compacted}
        mad (8|M0)               r100.0<1>:f   r234.0<1;0>:f     r201.0<1;0>:f     r195.0<1>:f      {Compacted}
        mad (8|M0)               r101.0<1>:f   r233.0<1;0>:f     r204.0<1;0>:f     r195.0<1>:f      {Compacted}
        mad (8|M0)               r102.0<1>:f   r232.0<1;0>:f     r8.0<1;0>:f       r195.0<1>:f      {Compacted}
        mad (8|M0)               r103.0<1>:f   r222.0<1;0>:f     r9.0<1;0>:f       r195.0<1>:f      {Compacted}
        mad (8|M0)               r104.0<1>:f   r221.0<1;0>:f     r12.0<1;0>:f      r195.0<1>:f      {Compacted}
        mad (8|M0)               r105.0<1>:f   r220.0<1;0>:f     r13.0<1;0>:f      r195.0<1>:f      {Compacted}
        mad (8|M0)               r106.0<1>:f   r219.0<1;0>:f     r17.0<1;0>:f      r195.0<1>:f      {Compacted}
        shr (8|M0)               r143.0<1>:ud  r224.0<1;1,0>:ud  r16.0<0;1,0>:d  
        mov (8|M0)               r134.0<1>:f   r67.0<4;1,0>:b                   {I@4}
        mov (8|M0)               r154.0<1>:f   r91.0<4;1,0>:b                   {I@3}
        mad (8|M0)               r112.0<1>:f   r19.0<1;0>:f      r34.0<1;0>:f      r112.7<0>:f      {Compacted}
        mad (8|M0)               r113.0<1>:f   r36.0<1;0>:f      r34.0<1;0>:f      r113.7<0>:f      {Compacted}
        mad (8|M0)               r116.0<1>:f   r37.0<1;0>:f      r34.0<1;0>:f      r116.7<0>:f      {Compacted}
        mad (8|M0)               r117.0<1>:f   r38.0<1;0>:f      r34.0<1;0>:f      r117.7<0>:f      {Compacted}
        mad (8|M0)               r120.0<1>:f   r39.0<1;0>:f      r34.0<1;0>:f      r120.7<0>:f      {Compacted}
        mad (8|M0)               r121.0<1>:f   r40.0<1;0>:f      r34.0<1;0>:f      r121.7<0>:f      {Compacted}
        mad (8|M0)               r124.0<1>:f   r41.0<1;0>:f      r34.0<1;0>:f      r124.7<0>:f      {Compacted}
        mad (8|M0)               r125.0<1>:f   r42.0<1;0>:f      r34.0<1;0>:f      r125.7<0>:f      {Compacted}
        mov (8|M0)               r155.0<4>:ub  r75.0<2;1,0>:ub                  {I@2}
        mad (8|M0)               r127.0<1>:f   r44.0<1;0>:f      r66.0<1;0>:f      r144.6<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r76.0<1;0>:f      r90.0<1;0>:f      r168.5<0>:f      {Compacted}
        mad (8|M0)               r136.0<1>:f   r68.0<1;0>:f      r66.0<1;0>:f      r145.6<0>:f      {Compacted}
        mad (8|M0)               r137.0<1>:f   r69.0<1;0>:f      r66.0<1;0>:f      r148.6<0>:f      {Compacted}
        mad (8|M0)               r138.0<1>:f   r70.0<1;0>:f      r66.0<1;0>:f      r149.6<0>:f      {Compacted}
        mad (8|M0)               r139.0<1>:f   r71.0<1;0>:f      r66.0<1;0>:f      r152.6<0>:f      {Compacted}
        mad (8|M0)               r140.0<1>:f   r72.0<1;0>:f      r66.0<1;0>:f      r153.6<0>:f      {Compacted}
        mad (8|M0)               r141.0<1>:f   r73.0<1;0>:f      r66.0<1;0>:f      r156.6<0>:f      {Compacted}
        mad (8|M0)               r142.0<1>:f   r74.0<1;0>:f      r66.0<1;0>:f      r157.6<0>:f      {Compacted}
        mad (8|M0)               r158.0<1>:f   r92.0<1;0>:f      r90.0<1;0>:f      r169.5<0>:f      {Compacted}
        mad (8|M0)               r159.0<1>:f   r93.0<1;0>:f      r90.0<1;0>:f      r172.5<0>:f      {Compacted}
        mad (8|M0)               r160.0<1>:f   r94.0<1;0>:f      r90.0<1;0>:f      r173.5<0>:f      {Compacted}
        mad (8|M0)               r161.0<1>:f   r95.0<1;0>:f      r90.0<1;0>:f      r176.5<0>:f      {Compacted}
        mad (8|M0)               r162.0<1>:f   r96.0<1;0>:f      r90.0<1;0>:f      r177.5<0>:f      {Compacted}
        mad (8|M0)               r163.0<1>:f   r97.0<1;0>:f      r90.0<1;0>:f      r180.5<0>:f      {Compacted}
        mad (8|M0)               r164.0<1>:f   r98.0<1;0>:f      r90.0<1;0>:f      r181.5<0>:f      {Compacted}
        mul (8|M0)               r182.0<1>:f   r217.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        mov (8|M0)               r198.0<1>:f   r143.0<4;1,0>:b                  {I@2}
        mad (8|M0)               r165.0<1>:f   r99.0<1;0>:f      r112.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r166.0<1>:f   r100.0<1;0>:f     r113.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r167.0<1>:f   r101.0<1;0>:f     r116.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r170.0<1>:f   r102.0<1;0>:f     r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r171.0<1>:f   r103.0<1;0>:f     r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r174.0<1>:f   r104.0<1;0>:f     r121.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r175.0<1>:f   r105.0<1;0>:f     r124.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r178.0<1>:f   r106.0<1;0>:f     r125.0<1;0>:f     r110.0<1>:f      {Compacted}
        mov (8|M0)               r202.0<1>:f   r155.0<4;1,0>:b                  {I@1}
        mad (8|M0)               r199.0<1>:f   acc2.0<1;0>:f     r154.0<1;0>:f     r168.6<0>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r127.0<1;0>:f     r134.0<1;0>:f     r144.7<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r136.0<1;0>:f     r134.0<1;0>:f     r145.7<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r137.0<1;0>:f     r134.0<1;0>:f     r148.7<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r138.0<1;0>:f     r134.0<1;0>:f     r149.7<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r139.0<1;0>:f     r134.0<1;0>:f     r152.7<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r140.0<1;0>:f     r134.0<1;0>:f     r153.7<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r141.0<1;0>:f     r134.0<1;0>:f     r156.7<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r142.0<1;0>:f     r134.0<1;0>:f     r157.7<0>:f      {Compacted}
        mad (8|M0)               r204.0<1>:f   r158.0<1;0>:f     r154.0<1;0>:f     r169.6<0>:f      {Compacted}
        mad (8|M0)               r2.0<1>:f     r159.0<1;0>:f     r154.0<1;0>:f     r172.6<0>:f      {Compacted}
        mad (8|M0)               r3.0<1>:f     r160.0<1;0>:f     r154.0<1;0>:f     r173.6<0>:f      {Compacted}
        mad (8|M0)               r4.0<1>:f     r161.0<1;0>:f     r154.0<1;0>:f     r176.6<0>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f    r162.0<1;0>:f     r154.0<1;0>:f     r177.6<0>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r163.0<1;0>:f     r154.0<1;0>:f     r180.6<0>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f    r164.0<1;0>:f     r154.0<1;0>:f     r181.6<0>:f      {Compacted}
        mul (8|M0)               r26.0<1>:f    r217.0<1;1,0>:f   r198.0<1;1,0>:f  {Compacted}
        mad (8|M0)               r15.0<1>:f    r165.0<1;0>:f     acc3.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r166.0<1;0>:f     acc4.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r167.0<1;0>:f     acc5.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r170.0<1;0>:f     acc6.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r171.0<1;0>:f     acc7.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r20.0<1>:f    r174.0<1;0>:f     acc0.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r175.0<1;0>:f     acc1.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               r22.0<1>:f    r178.0<1;0>:f     acc2.0<1;0>:f     r182.0<1>:f      {Compacted}
        mad (8|M0)               acc3.0<1>:f   r199.0<1;0>:f     r202.0<1;0>:f     r168.7<0>:f      {Compacted}
        mad (8|M0)               acc4.0<1>:f   r204.0<1;0>:f     r202.0<1;0>:f     r169.7<0>:f      {Compacted}
        mad (8|M0)               acc5.0<1>:f   r2.0<1;0>:f       r202.0<1;0>:f     r172.7<0>:f      {Compacted}
        mad (8|M0)               acc6.0<1>:f   r3.0<1;0>:f       r202.0<1;0>:f     r173.7<0>:f      {Compacted}
        mad (8|M0)               acc7.0<1>:f   r4.0<1;0>:f       r202.0<1;0>:f     r176.7<0>:f      {Compacted}
        mad (8|M0)               acc0.0<1>:f   r12.0<1;0>:f      r202.0<1;0>:f     r177.7<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   r13.0<1;0>:f      r202.0<1;0>:f     r180.7<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   r14.0<1;0>:f      r202.0<1;0>:f     r181.7<0>:f      {Compacted}
        mad (8|M0)               r235.0<1>:f   r15.0<1;0>:f      acc3.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r234.0<1>:f   r16.0<1;0>:f      acc4.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r233.0<1>:f   r17.0<1;0>:f      acc5.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r232.0<1>:f   r18.0<1;0>:f      acc6.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r222.0<1>:f   r19.0<1;0>:f      acc7.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r221.0<1>:f   r20.0<1;0>:f      acc0.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r220.0<1>:f   r21.0<1;0>:f      acc1.0<1;0>:f     r26.0<1>:f       {Compacted}
        mad (8|M0)               r219.0<1>:f   r22.0<1;0>:f      acc2.0<1;0>:f     r26.0<1>:f       {Compacted}
(~f0.1) goto (8|M0)                          L7384                  L7384                
L7360:
(W)     add (1|M0)               r208.3<1>:d   r208.3<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L1256                                
L7384:
        join (8|M0)                          L7456                                
L7400:
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r206.3<0;1,0>:d   0:w              
(~f0.0) goto (8|M0)                          L7456                  L7456                
L7432:
(W)     add (1|M0)               r206.3<1>:d   r206.3<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L1072                                
L7456:
        join (8|M0)                          L7472                                
L7472:
(W)     shl (1|M0)               r2.0<1>:d     r6.7<0;1,0>:d     7:w               {Compacted}
        shl (8|M0)               r4.0<1>:d     r210.0<1;1,0>:d   2:w               {Compacted}
        add (8|M0)               r7.0<1>:d     r2.0<0;1,0>:d     r4.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r8.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       512:w              
        add3 (8|M0)              r9.0<1>:d     r2.0<0;0>:d       r4.0<1;0>:d       1024:w              
        add3 (8|M0)              r10.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       1536:w              
        add3 (8|M0)              r11.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2048:w              
        send.slm (8|M0)          null     r7      r235:1  0x0            0x02000504           {A@5,$8} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r12.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       2560:w              
        send.slm (8|M0)          null     r8      r234:1  0x0            0x02000504           {A@5,$9} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r13.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       3072:w              
        send.slm (8|M0)          null     r9      r233:1  0x0            0x02000504           {A@5,$10} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r14.0<1>:d    r2.0<0;0>:d       r4.0<1;0>:d       3584:w              
        send.slm (8|M0)          null     r10     r232:1  0x0            0x02000504           {A@5,$11} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r11     r222:1  0x0            0x02000504           {A@4,$12} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r12     r221:1  0x0            0x02000504           {A@3,$13} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r13     r220:1  0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
        send.slm (8|M0)          null     r14     r219:1  0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r15      r205    null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r16.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r16.10<1>:ub  r205.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r15.0<1;1,0>:ud                  {$0.dst}
(W)     send.gtwy (1|M0)         null     r16     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        mov (8|M0)               r225.0<1>:d   r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r17.0<1>:d    24:w                              
(W)     shl (1|M0)               r22.0<1>:d    r5.5<0;1,0>:d     3:w               {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.4<0;1,0>:d                    {A@1}
        shr (8|M0)               r240.0<1>:ud  r225.0<1;1,0>:ud  5:w               {I@4}
(W)     bfn.0xF8 (1|M0)          r208.4<1>:ud  r225.0<0;0>:ud    r17.0<0;0>:ud     r206.0<0>:ud     {I@4} // s0&s1|s2
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r240.0<1;1,0>:ud  r206.2<0;1,0>:ud {I@2}
(W)     shl (1|M0)               r20.0<1>:d    r208.4<0;1,0>:d   2:w               {Compacted,I@2}
(W)     add (1|M0)               r21.0<1>:d    r208.4<0;1,0>:d   r5.5<0;1,0>:d   
(W)     mov (1|M0)               r23.0<1>:f    r20.0<0;1,0>:f                   {Compacted,I@2}
(W)     add (1|M0)               r25.0<1>:d    r20.0<0;1,0>:d    r22.0<0;1,0>:d   {Compacted}
(W)     mad (1|M0)               r26.0<1>:d    r20.0<0;0>:d      r5.5<0;0>:d       12:w              
(W)     shl (1|M0)               r24.0<1>:d    r21.0<0;1,0>:d    2:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.ugm (1|M0)          r227     r23     null:0  a0.0        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r229     r25     null:0  a0.0        0x2210C500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r230     r26     null:0  a0.0        0x2210C500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(W)     send.ugm (1|M0)          r228     r24     null:0  a0.0        0x2210C500           {ExBSO,A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.0]
(~f1.0) goto (8|M0)                          L13008                  L13008                
L8080:
        shl (8|M0)               r231.0<1>:d   r225.0<1;1,0>:d   2:w               {Compacted}
        shl (8|M0)               r16.0<1>:d    r240.0<1;1,0>:d   9:w               {Compacted,$1.src}
(W)     mov (1|M0)               r211.2<1>:d   124:w                              
        add (8|M0)               r2.0<1>:d     r206.1<0;1,0>:d   r240.0<1;1,0>:d  {Compacted}
(W)     mov (1|M0)               r208.5<1>:f   0xBF317200:f                              
(W)     mov (1|M0)               r208.6<1>:f   0xB5BFBE8E:f                              
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.src}
        bfn.0xEA (8|M0)          r25.0<1>:ud   r16.0<1;0>:ud     r231.0<1;0>:ud    r211.2<0>:ud     {I@3} // s0|s1&s2
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@3}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
        shl (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted,$13.src}
(W)     mov (1|M0)               r90.0<1>:hf   0x1:hf                             
        send.slm (8|M0)          r30      r25     null:0  0x0            0x02100500           {A@4,$6} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r31.0<1>:d    r25.0<1;1,0>:d    128:w               {Compacted}
        or (8|M0)                r35.0<1>:d    r25.0<1;1,0>:d    256:w               {Compacted}
        or (8|M0)                r39.0<1>:d    r25.0<1;1,0>:d    384:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@6}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted}
        send.slm (8|M0)          r34      r31     null:0  0x0            0x02100500           {A@5,$7} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r35     null:0  0x0            0x02100500           {A@4,$0} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r42      r39     null:0  0x0            0x02100500           {A@3,$8} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,$8.src}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted,$11.src}
        send.ugm (8|M0)          r18      r12     null:0  a0.0        0x22403500           {ExBSO,$9} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        sync.nop                             null                             {Compacted,$9.src}
(W)     add (1|M0)               r8.0<1>:d     r208.4<0;1,0>:d   r5.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r9.0<1>:d     r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$10.src}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r30.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r44.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    -1.442695e+00:f               {$7.dst}
        mul (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {$0.dst}
        mul (8|M0)               acc4.0<1>:f   r42.0<1;1,0>:f    -1.442695e+00:f               {$8.dst}
        sync.nop                             null                             {Compacted,$12.src}
(W)     shl (1|M0)               r11.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@3}
        mad (8|M0)               acc5.0<1>:f   -r30.0<1;0>:f     r44.0<1;0>:f      r208.5<0>:f      {Compacted,F@4}
        rndz (8|M0)              r52.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r60.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     mach (1|M0)              r14.0<1>:d    r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted,$15.src}
        sync.nop                             null                             {Compacted,$14.src}
(W)     add (1|M0)               r13.0<1>:d    r208.4<0;1,0>:d   r9.0<0;1,0>:d    {Compacted,I@4}
        mad (8|M0)               r54.0<1>:f    acc5.0<1;0>:f     r44.0<1;0>:f      r208.6<0>:f      {Compacted}
        mad (8|M0)               r58.0<1>:f    -r34.0<1;0>:f     r52.0<1;0>:f      r208.5<0>:f      {Compacted,F@3}
        mad (8|M0)               acc2.0<1>:f   -r38.0<1;0>:f     r60.0<1;0>:f      r208.5<0>:f      {Compacted,F@3}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        rndz (8|M0)              r68.0<1>:f    acc4.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               r54.0<1>:f    r54.0<1;1,0>:f    1.442695e+00:f               {F@4}
        mad (8|M0)               acc3.0<1>:f   r58.0<1;0>:f      r52.0<1;0>:f      r208.6<0>:f      {Compacted,F@4}
        sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r17      r11     null:0  a0.2        0x2210C500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r23.0<1>:d    r208.4<0;1,0>:d   r14.0<0;1,0>:d   {Compacted,I@3}
(W)     shl (1|M0)               r22.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@3}
(W)     mach (1|M0)              r24.0<1>:d    r10.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted,$5.src}
        mad (8|M0)               acc0.0<1>:f   acc2.0<1;0>:f     r60.0<1;0>:f      r208.6<0>:f      {Compacted,A@1}
        math.exp (8|M0)          r69.0<1>:f    r44.0<1;1,0>:f                   {$6}
        mul (8|M0)               r62.0<1>:f    acc3.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r70.0<1>:f    r54.0<1;1,0>:f                   {@4,$7}
        mad (8|M0)               acc1.0<1>:f   -r42.0<1;0>:f     r68.0<1;0>:f      r208.5<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.ugm (1|M0)          r26      r22     null:0  a0.2        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     shl (1|M0)               r27.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r28.0<1>:d    r208.4<0;1,0>:d   r24.0<0;1,0>:d   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r75.0<1>:f    r52.0<1;1,0>:f                   {$10}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$6.dst}
        math.exp (8|M0)          r76.0<1>:f    r62.0<1;1,0>:f                   {@4,$11}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r68.0<1;0>:f      r208.6<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r32      r27     null:0  a0.2        0x2210C500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r78.0<1>:f    r60.0<1;1,0>:f                   {$13}
(W)     shl (1|M0)               r33.0<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@1}
        math.exp (8|M0)          r79.0<1>:f    r71.0<1;1,0>:f                   {@3,$14}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r30.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r34.0<1;1,0>:f    105.0:f              
        add (8|M0)               r69.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r77.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r36      r33     null:0  a0.2        0x2210C500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(f0.0)  mov (8|M0)               r69.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f0.1   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r34.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$13.dst}
        math.exp (8|M0)          r80.0<1>:f    r68.0<1;1,0>:f                   {$0}
        add (8|M0)               r75.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r81.0<1>:f    r77.0<1;1,0>:f                   {@6,$6}
(~f1.1) sel (8|M0)               r82.0<1>:f    r69.0<1;1,0>:f    inf:f               {F@5}
(f1.0)  mov (8|M0)               r75.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
(f0.1)  mov (8|M0)               r78.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r42.0<1;1,0>:f    105.0:f              
(~f0.0) sel (8|M0)               r83.0<1>:f    r75.0<1;1,0>:f    inf:f               {F@5}
        sync.nop                             null                             {Compacted,$6.dst}
        mul (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$0.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r42.0<1;1,0>:f    -105.0:f              
        and (8|M0)    (eq)f0.0   r84.0<1>:d    r82.0<1;1,0>:d    2139095040:d               {F@3}
(~f1.1) sel (8|M0)               r85.0<1>:f    r78.0<1;1,0>:f    inf:f              
        and (8|M0)    (eq)f1.1   r86.0<1>:d    r83.0<1;1,0>:d    2139095040:d               {F@1}
        add (8|M0)               r80.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r80.0<1>:f    1.0:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r82.0<1;1,0>:d    8388607:d               {F@1}
(W)     mov (1|M0)               r88.0<1>:f    0x4F800000:f                               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r236.0<1>:d   r240.0<1;1,0>:d   4:w               {Compacted}
(~f0.1) sel (8|M0)               r89.0<1>:f    r80.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               r87.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r84.0<1;1,0>:ud   0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r84.0<1;1,0>:d    0:w              
(f1.0)  sel (8|M0)               r94.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
(f0.0)  sel (8|M0)               r91.0<1>:f    r88.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.0<1>:uw    r87.0<0;1,0>:uw                  {I@4}
        and (8|M0)    (eq)f0.0   null<1>:d     r83.0<1;1,0>:d    8388607:d               {F@1}
(W)     mach (1|M0)              r124.0<1>:d   r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(f0.1)  mov (8|M0)               r91.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r86.0<1;1,0>:d    0:w               {F@1}
(f1.1)  sel (8|M0)               r92.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.1   r93.0<1>:d    r85.0<1;1,0>:d    2139095040:d              
(f1.0)  sel (8|M0)               r96.0<1>:f    r88.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r86.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r100.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r85.0<1;1,0>:d    8388607:d              
        mul (8|M0)               r101.0<1>:f   r82.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted}
(W)     mov (1|M0)               r95.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r97.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   r98.0<1>:d    r89.0<1;1,0>:d    2139095040:d              
(f1.1)  sel (8|M0)               r102.0<1>:f   r88.0<0;1,0>:f    1.0:f              
(f1.0)  mov (8|M0)               r96.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r93.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r105.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r89.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f1.1   null<1>:uw    r92.0<1;1,0>:uw   r94.0<1;1,0>:uw 
        sync.nop                             null                             {Compacted,$1.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$9.dst}
(W)     mov (1|M0)               r99.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r93.0<1;1,0>:d    0:w              
        math.inv (8|M0)          r101.0<1>:f   r101.0<1;1,0>:f                  {$7}
(f1.0)  mov (8|M0)               r102.0<1>:f   0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r99.0<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r106.0<1>:uw  f0.0<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r104.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r98.0<1;1,0>:ud   0x64000000:ud             
        cmp (8|M0)    (eq)f0.0   null<1>:d     r98.0<1;1,0>:d    0:w               {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r107.0<1>:f   r83.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted,$2.dst}
(f1.0)  sel (8|M0)               r109.0<1>:f   r88.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.0<1>:uw    r95.0<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r97.0<1;1,0>:uw   r100.0<1;1,0>:uw
(W)     mov (1|M0)               r108.0<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(f0.0)  sel (8|M0)               r112.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        or (8|M0)     (ne)f0.1   null<1>:uw    r104.0<1;1,0>:uw  r105.0<1;1,0>:uw {I@7}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               r114.0<1>:f   r85.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r107.0<1>:f   r107.0<1;1,0>:f                  {$9}
(W)     mov (1|M0)               r95.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r106.0<0;1,0>:uw                
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r82.0<1;1,0>:f   {I@7}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r228.0<1;1,0>:f  {Compacted,$5.dst}
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   acc0.0<1;1,0>:f  {$7.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r114.0<1>:f   r114.0<1;1,0>:f                  {@5,$10}
(f1.0)  sel (8|M0)               r113.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r108.0<0;1,0>:uw                 {I@7}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r229.0<1;1,0>:f  {Compacted,$3.dst}
        mul (8|M0)               acc3.0<1>:f   r36.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$15.dst}
        mul (8|M0)               acc4.0<1>:f   r107.0<1;1,0>:f   acc1.0<1;1,0>:f  {$9.dst}
        or (8|M0)     (ne)f0.0   null<1>:uw    r112.0<1;1,0>:uw  r113.0<1;1,0>:uw {I@2}
        mul (8|M0)               r101.0<1>:f   acc0.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted}
(f1.1)  mov (8|M0)               r101.0<1>:f   1.0:f                              
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r85.0<1;1,0>:f  
(f1.0)  mov (8|M0)               r109.0<1>:f   0x2F800000:f                              
(W)     not (1|M0)               f1.0<1>:uw    r95.0<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r230.0<1;1,0>:f  {Compacted,$4.dst}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f  {$10.dst}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r117.0<1>:f   r89.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted}
        mul (8|M0)               r107.0<1>:f   acc4.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   0.0:f               {Compacted}
        mul (8|M0)               r114.0<1>:f   acc2.0<1;1,0>:f   r102.0<1;1,0>:f  {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r83.0<1;1,0>:f   {I@2}
        math.inv (8|M0)          r117.0<1>:f   r117.0<1;1,0>:f                  {@5,$11}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r89.0<1;1,0>:f   {I@1}
(f0.1)  mov (8|M0)               r114.0<1>:f   1.0:f                              
(W)     add (1|M0)               r125.0<1>:d   r124.0<0;1,0>:d   r208.4<0;1,0>:d  {Compacted}
(f1.0)  mov (8|M0)               r107.0<1>:f   1.0:f                              
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f  {$11.dst}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r236.0<1;1,0>:ud  r206.2<0;1,0>:ud {F@3}
(W)     shl (1|M0)               r126.0<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@2}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r107.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,F@2}
(f0.0)  mov (8|M0)               r117.0<1>:f   1.0:f                              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted}
        add (8|M0)               r117.0<1>:f   acc0.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r126    r117:1  a0.0        0x2200B704           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
(~f0.1) goto (8|M0)                          L13008                  L13008                
L10608:
        shl (8|M0)               r16.0<1>:d    r236.0<1;1,0>:d   9:w               {Compacted}
        add3 (8|M0)              r2.0<1>:d     r206.1<0;0>:d     r240.0<1;0>:d     4:w              
(W)     mov (1|M0)               a0.2<1>:ud    r6.3<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               a0.0<1>:ud    r6.5<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               r88.0<1>:f    0x4F800000:f                               {Compacted}
        bfn.0xEA (8|M0)          r25.0<1>:ud   r16.0<1;0>:ud     r231.0<1;0>:ud    r211.2<0>:ud     {I@4} // s0|s1&s2
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@4}
        shl (8|M0)               r12.0<1>:d    r2.0<1;1,0>:d     4:w               {Compacted}
(W)     mov (1|M0)               r90.0<1>:hf   0x1:hf                             
        send.slm (8|M0)          r30      r25     null:0  0x0            0x02100500           {A@3,$13} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r31.0<1>:d    r25.0<1;1,0>:d    128:w               {Compacted}
        or (8|M0)                r35.0<1>:d    r25.0<1;1,0>:d    256:w               {Compacted}
        or (8|M0)                r39.0<1>:d    r25.0<1;1,0>:d    384:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
        add (8|M0)               r4.0<1>:d     r3.0<1;1,0>:d     1:w               {Compacted}
        send.slm (8|M0)          r34      r31     null:0  0x0            0x02100500           {A@5,$14} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r38      r35     null:0  0x0            0x02100500           {A@4,$15} // wr:1+0, rd:1; load.slm.d32.a32
        send.slm (8|M0)          r42      r39     null:0  0x0            0x02100500           {A@3,$0} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mach (1|M0)              r5.0<1>:d     r3.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        add (8|M0)               r7.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r4.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@3}
        add (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        send.ugm (8|M0)          r18      r12     null:0  a0.0        0x22403500           {ExBSO,$1} // wr:1+0, rd:4; load.ugm.d32x4.a32.bss[a0.0]
        mul (8|M0)               acc2.0<1>:f   r30.0<1;1,0>:f    -1.442695e+00:f               {$13.dst}
(W)     add (1|M0)               r8.0<1>:d     r208.4<0;1,0>:d   r5.0<0;1,0>:d    {Compacted,I@4}
(W)     mach (1|M0)              r9.0<1>:d     r4.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r7.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@5}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r30.0<1;1,0>:f    105.0:f              
        rndz (8|M0)              r44.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    -1.442695e+00:f               {$14.dst}
        mul (8|M0)               acc3.0<1>:f   r38.0<1;1,0>:f    -1.442695e+00:f               {$15.dst}
(W)     shl (1|M0)               r11.0<1>:d    r8.0<0;1,0>:d     2:w               {Compacted,I@3}
(W)     mach (1|M0)              r14.0<1>:d    r7.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        mad (8|M0)               r50.0<1>:f    -r30.0<1;0>:f     r44.0<1;0>:f      r208.5<0>:f      {Compacted,F@3}
        rndz (8|M0)              r52.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        rndz (8|M0)              r60.0<1>:f    acc3.0<1;1,0>:f                  {Compacted}
(W)     add (1|M0)               r13.0<1>:d    r208.4<0;1,0>:d   r9.0<0;1,0>:d    {Compacted,I@4}
(W)     mul (1|M0)               acc0.0<1>:d   r10.0<0;1,0>:d    r5.10<0;1,0>:uw  {Compacted}
        mad (8|M0)               acc2.0<1>:f   r50.0<1;0>:f      r44.0<1;0>:f      r208.6<0>:f      {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   -r34.0<1;0>:f     r52.0<1;0>:f      r208.5<0>:f      {Compacted,F@3}
        mad (8|M0)               acc4.0<1>:f   -r38.0<1;0>:f     r60.0<1;0>:f      r208.5<0>:f      {Compacted,F@3}
        mul (8|M0)               acc5.0<1>:f   r42.0<1;1,0>:f    -1.442695e+00:f               {$0.dst}
        sync.nop                             null                             {Compacted,I@4}
(W)     send.ugm (1|M0)          r17      r11     null:0  a0.2        0x2210C500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        mul (8|M0)               r54.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc2.0<1>:f   acc3.0<1;0>:f     r52.0<1;0>:f      r208.6<0>:f      {Compacted}
(W)     add (1|M0)               r23.0<1>:d    r208.4<0;1,0>:d   r14.0<0;1,0>:d   {Compacted,I@3}
(W)     mach (1|M0)              r24.0<1>:d    r10.0<0;1,0>:d    r5.5<0;1,0>:d    {Compacted}
(W)     shl (1|M0)               r22.0<1>:d    r13.0<0;1,0>:d    2:w               {Compacted,I@4}
        mad (8|M0)               acc0.0<1>:f   acc4.0<1;0>:f     r60.0<1;0>:f      r208.6<0>:f      {Compacted,A@2}
        math.exp (8|M0)          r69.0<1>:f    r44.0<1;1,0>:f                   {$3}
        mul (8|M0)               r62.0<1>:f    acc2.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r70.0<1>:f    r54.0<1;1,0>:f                   {@4,$4}
        rndz (8|M0)              r68.0<1>:f    acc5.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r26      r22     null:0  a0.2        0x2210C500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(W)     shl (1|M0)               r27.0<1>:d    r23.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r28.0<1>:d    r208.4<0;1,0>:d   r24.0<0;1,0>:d   {Compacted}
        mul (8|M0)               r71.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r75.0<1>:f    r52.0<1;1,0>:f                   {$6}
        mad (8|M0)               acc0.0<1>:f   -r42.0<1;0>:f     r68.0<1;0>:f      r208.5<0>:f      {Compacted,F@2}
        math.exp (8|M0)          r76.0<1>:f    r62.0<1;1,0>:f                   {$7}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r69.0<1;1,0>:f    r70.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@2}
(W)     send.ugm (1|M0)          r32      r27     null:0  a0.2        0x2210C500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
        math.exp (8|M0)          r78.0<1>:f    r60.0<1;1,0>:f                   {$9}
(W)     shl (1|M0)               r33.0<1>:d    r28.0<0;1,0>:d    2:w               {Compacted,I@1}
        math.exp (8|M0)          r79.0<1>:f    r71.0<1;1,0>:f                   {@3,$10}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r30.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r34.0<1;1,0>:f    105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r208.6<0>:f      {Compacted}
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc2.0<1>:f   r75.0<1;1,0>:f    r76.0<1;1,0>:f   {Compacted,$6.dst}
        add (8|M0)               r69.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r36      r33     null:0  a0.2        0x2210C500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32x8t.a32.bss[a0.2]
(f1.1)  mov (8|M0)               r69.0<1>:f    1.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r38.0<1;1,0>:f    105.0:f              
        cmp (8|M0)    (lt)f1.0   null<1>:f     r34.0<1;1,0>:f    -105.0:f              
        sync.nop                             null                             {Compacted,$10.dst}
        mul (8|M0)               acc1.0<1>:f   r78.0<1;1,0>:f    r79.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r77.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        add (8|M0)               r75.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
(~f0.1) sel (8|M0)               r82.0<1>:f    r69.0<1;1,0>:f    inf:f               {F@6}
(f0.0)  mov (8|M0)               r75.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r38.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r80.0<1>:f    r68.0<1;1,0>:f                   {$13}
        add (8|M0)               r78.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r81.0<1>:f    r77.0<1;1,0>:f                   {@6,$14}
(f1.1)  mov (8|M0)               r78.0<1>:f    1.0:f                              
(~f1.0) sel (8|M0)               r83.0<1>:f    r75.0<1;1,0>:f    inf:f               {F@4}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r42.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.0   r84.0<1>:d    r82.0<1;1,0>:d    2139095040:d               {F@2}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    r81.0<1;1,0>:f   {Compacted,$13.dst}
(~f0.1) sel (8|M0)               r85.0<1>:f    r78.0<1;1,0>:f    inf:f              
        and (8|M0)    (eq)f0.1   r86.0<1>:d    r83.0<1;1,0>:d    2139095040:d               {F@1}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r42.0<1;1,0>:f    -105.0:f              
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.10<0;1,0>:uw  {Compacted}
        add (8|M0)               r80.0<1>:f    r80.0<1;1,0>:f    1.0:f               {Compacted}
(f0.0)  mov (8|M0)               r80.0<1>:f    1.0:f                              
(f1.0)  sel (8|M0)               r91.0<1>:f    r88.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r84.0<1;1,0>:ud   0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r84.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r87.0<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(~f1.1) sel (8|M0)               r89.0<1>:f    r80.0<1;1,0>:f    inf:f              
        and (8|M0)    (eq)f0.1   null<1>:d     r82.0<1;1,0>:d    8388607:d              
(W)     mach (1|M0)              r124.0<1>:d   r2.0<0;1,0>:d     r5.5<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               a0.0<1>:ud    r6.6<0;1,0>:d                    {A@1}
(W)     mov (1|M0)               f1.1<1>:uw    r87.0<0;1,0>:uw                  {A@1}
(f1.0)  mov (8|M0)               r91.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r86.0<1;1,0>:d    0:w               {F@1}
(f0.0)  sel (8|M0)               r92.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   r93.0<1>:d    r85.0<1;1,0>:d    2139095040:d              
(f0.1)  sel (8|M0)               r94.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r83.0<1;1,0>:d    8388607:d              
        mul (8|M0)               r101.0<1>:f   r82.0<1;1,0>:f    r91.0<1;1,0>:f   {Compacted}
(f1.1)  sel (8|M0)               r96.0<1>:f    r88.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r86.0<1;1,0>:ud   0x64000000:ud              {F@1}
(W)     mov (1|M0)               r95.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r97.0<1>:uw   r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f1.0   r98.0<1>:d    r89.0<1;1,0>:d    2139095040:d              
(f0.0)  sel (8|M0)               r102.0<1>:f   r88.0<0;1,0>:f    1.0:f              
(f0.1)  sel (8|M0)               r100.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r85.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f0.0   null<1>:uw    r92.0<1;1,0>:uw   r94.0<1;1,0>:uw  {A@1}
(f1.1)  mov (8|M0)               r96.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r93.0<1;1,0>:ud   0x64000000:ud              {F@1}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$1.dst}
(W)     mov (1|M0)               r99.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r93.0<1;1,0>:d    0:w              
        math.inv (8|M0)          r101.0<1>:f   r101.0<1;1,0>:f                  {$15}
(f1.1)  mov (8|M0)               r102.0<1>:f   0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r99.0<0;1,0>:uw                  {A@1}
(f0.1)  sel (8|M0)               r105.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r89.0<1;1,0>:d    8388607:d              
(f1.0)  sel (8|M0)               r104.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r98.0<1;1,0>:ud   0x64000000:ud             
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r107.0<1>:f   r83.0<1;1,0>:f    r96.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r227.0<1;1,0>:f  {Compacted}
(f1.1)  sel (8|M0)               r109.0<1>:f   r88.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r95.0<0;1,0>:uw                  {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r97.0<1;1,0>:uw   r100.0<1;1,0>:uw
(W)     mov (1|M0)               r106.0<1>:uw  f0.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               r108.0<1>:uw  f1.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r98.0<1;1,0>:d    0:w              
        or (8|M0)     (ne)f1.0   null<1>:uw    r104.0<1;1,0>:uw  r105.0<1;1,0>:uw {I@7}
        mul (8|M0)               acc1.0<1>:f   r26.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,$5.dst}
        mul (8|M0)               r114.0<1>:f   r85.0<1;1,0>:f    r102.0<1;1,0>:f  {Compacted}
        math.inv (8|M0)          r107.0<1>:f   r107.0<1;1,0>:f                  {$0}
(W)     mov (1|M0)               r95.0<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.1<1>:uw    r106.0<0;1,0>:uw                 {I@5}
(f0.1)  sel (8|M0)               r112.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r82.0<1;1,0>:f  
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r228.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r32.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   acc0.0<1;1,0>:f  {$15.dst}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r114.0<1>:f   r114.0<1;1,0>:f                  {@5,$1}
(f1.1)  sel (8|M0)               r113.0<1>:uw  r90.0<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r108.0<0;1,0>:uw                 {I@7}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r229.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc3.0<1>:f   r36.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc4.0<1>:f   r107.0<1;1,0>:f   acc1.0<1;1,0>:f  {$0.dst}
        or (8|M0)     (ne)f0.1   null<1>:uw    r112.0<1;1,0>:uw  r113.0<1;1,0>:uw {I@2}
        mul (8|M0)               r101.0<1>:f   acc0.0<1;1,0>:f   r91.0<1;1,0>:f   {Compacted}
(f0.0)  mov (8|M0)               r101.0<1>:f   1.0:f                              
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r85.0<1;1,0>:f  
(f1.1)  mov (8|M0)               r109.0<1>:f   0x2F800000:f                              
(W)     not (1|M0)               f1.1<1>:uw    r95.0<0;1,0>:uw                  {F@1}
        mul (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r230.0<1;1,0>:f  {Compacted}
        mul (8|M0)               acc2.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f  {$1.dst}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r117.0<1>:f   r89.0<1;1,0>:f    r109.0<1;1,0>:f  {Compacted,$12.src}
        mul (8|M0)               r107.0<1>:f   acc4.0<1;1,0>:f   r96.0<1;1,0>:f   {Compacted}
        add (8|M0)               acc3.0<1>:f   r101.0<1;1,0>:f   0.0:f               {Compacted}
        mul (8|M0)               r114.0<1>:f   acc2.0<1;1,0>:f   r102.0<1;1,0>:f  {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r83.0<1;1,0>:f   {I@2}
        math.inv (8|M0)          r117.0<1>:f   r117.0<1;1,0>:f                  {@5,$2}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r89.0<1;1,0>:f   {I@1}
(f1.0)  mov (8|M0)               r114.0<1>:f   1.0:f                              
(W)     add (1|M0)               r125.0<1>:d   r124.0<0;1,0>:d   r208.4<0;1,0>:d  {Compacted}
(f1.1)  mov (8|M0)               r107.0<1>:f   1.0:f                              
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   acc0.0<1;1,0>:f  {$2.dst}
(W)     shl (1|M0)               r126.0<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   acc3.0<1;1,0>:f   r107.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,F@2}
(f0.1)  mov (8|M0)               r117.0<1>:f   1.0:f                              
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted}
        add (8|M0)               r117.0<1>:f   acc0.0<1;1,0>:f   r117.0<1;1,0>:f  {Compacted,F@2}
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   0.25:f               {Compacted,F@1}
(W)     send.ugm (1|M0)          null     r126    r117:1  a0.0        0x2200B704           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d64x4t.a32.bss[a0.0]
L13008:
        join (8|M0)                          L13024                                
L13024:
(W)     mov (8|M0)               r255.0<1>:f   r205.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L13048:
(W)     mov (16|M0)              null<1>:ud    0xCB9D9FC:ud                             
(W)     mov (16|M0)              null<1>:ud    0x4F97DCDB:ud                             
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
