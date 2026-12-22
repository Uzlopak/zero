// dense_proj_q8, 256 GRF per thread: ocloc compile of shaders/qwen4/dense/dense_proj_q8.cl with -cl-intel-256-GRF-per-thread, then ocloc disasm. Not hand-edited.
L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r255    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r56.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
(W)     and (1|M0)               r4.0<1>:d     r2.0<0;1,0>:d     31:w               {Compacted,A@1}
(W)     shl (1|M0)               r2.2<1>:d     r56.1<0;1,0>:d    4:w               {I@3}
(W)     shl (1|M0)               r3.0<1>:d     r56.8<0;1,0>:ub   1:w              
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r4.0<0;1,0>:d     0:w               {I@3}
(W)     add (1|M0)               r57.0<1>:d    r2.2<0;1,0>:d     r3.0<0;1,0>:d    {Compacted,I@2}
(W&f1.0) cmp (16|M0)  (lt)f1.0   null<1>:d     r57.0<0;1,0>:ud   r2.1<0;1,0>:ud   {I@1}
(~f1.0) goto (16|M0)                         L3816                  L3816                
L208:
(W)     mov (8|M0)               r216.0<1>:w   0x76543210:v                              
(W)     shr (1|M0)               r57.1<1>:ud   r2.0<0;1,0>:ud    4:w              
(W)     add (8|M0)               r216.8<1>:w   r216.0<1;1,0>:w   8:w               {I@2}
        mov (16|M0)              r226.0<1>:d   r216.0<1;1,0>:uw                 {I@1}
        cmp (16|M0)   (gt)f0.1   null<1>:d     r57.1<0;1,0>:ud   r226.0<1;1,0>:ud {I@1}
(f0.1)  goto (16|M0)                         L344                  L344                
L304:
        mov (16|M0)              r228.0<1>:ud  0x0:ud                             
        mov (16|M0)              r230.0<1>:f   0.0:f                               {Compacted}
        goto (16|M0)                         L344                  L3016                
L344:
        join (16|M0)                         L3016                                
L360:
(W)     add (1|M0)               r2.2<1>:d     r2.1<0;1,0>:d     -1:w              
(W)     or (1|M0)                r4.0<1>:d     r57.0<0;1,0>:d    1:w               {Compacted}
        mov (16|M0)              r228.0<1>:f   0.0:f                               {Compacted,I@5}
        mov (16|M0)              r230.0<1>:f   0.0:f                               {Compacted}
(W)     sel (1|M0)    (lt)f0.0   r3.0<1>:ud    r57.0<0;1,0>:ud   r2.2<0;1,0>:ud   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r5.0<1>:ud    r4.0<0;1,0>:ud    r2.2<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r57.2<1>:d    r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r234.0<1>:d   r1.1<0;1,0>:d                   
(W)     mov (1|M0)               r57.3<1>:d    r1.2<0;1,0>:d                   
(W)     mul (1|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r57.2<0;1,0>:uw  {Compacted,I@5}
(W)     mov (1|M0)               r57.4<1>:d    r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r57.5<1>:d    r1.4<0;1,0>:d                   
(W)     mach (1|M0)              r217.0<1>:d   r3.0<0;1,0>:d     r57.1<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r5.0<0;1,0>:d     r57.2<0;1,0>:uw  {Compacted,I@7}
(W)     mov (1|M0)               r57.6<1>:d    r1.5<0;1,0>:d                   
(W)     mach (1|M0)              r232.0<1>:d   r5.0<0;1,0>:d     r57.1<0;1,0>:d   {Compacted}
L560:
        shl (16|M0)              r4.0<1>:d     r226.0<1;1,0>:d   2:w               {Compacted}
        add (16|M0)              r19.0<1>:d    r217.0<0;1,0>:d   r226.0<1;1,0>:d  {Compacted,I@5}
        add (16|M0)              r33.0<1>:d    r232.0<0;1,0>:d   r226.0<1;1,0>:d  {Compacted,I@3}
        shl (16|M0)              r6.0<1>:d     r4.0<1;1,0>:d     4:w               {Compacted,I@3}
        shr (16|M0)              r4.0<1>:ud    r4.0<1;1,0>:ud    28:w              
        shl (16|M0)              r24.0<1>:d    r19.0<1;1,0>:d    4:w               {Compacted,I@4}
        addc (8|M0)              r8.0<1>:ud    r6.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn,Compacted,I@3}
        and (16|M0)              r31.0<1>:d    r19.0<1;1,0>:d    -4:w               {Compacted}
        shl (16|M0)              r38.0<1>:d    r33.0<1;1,0>:d    4:w               {Compacted}
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r4.0<1;0>:ud      r234.0<0>:ud     {I@5}
        addc (8|M8)              r9.0<1>:ud    r7.0<1;1,0>:ud    r57.2<0;1,0>:ud  {AccWrEn}
        shr (16|M0)              r48.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        shr (16|M0)              r52.0<1>:ud   r33.0<1;1,0>:ud   28:w              
        add3 (8|M8)              r11.0<1>:ud   acc0.0<1;0>:ud    r5.0<1;0>:ud      r234.0<0>:ud    
        addc (8|M0)              r12.0<1>:ud   r8.0<1;1,0>:ud    0x10:ud              {AccWrEn,Compacted,I@7}
        mov (8|M0)               r98.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M8)               r100.0<2>:d   r9.0<1;1,0>:d                    {I@6}
        mov (8|M0)               r98.1<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r100.1<2>:d   r11.0<1;1,0>:d                   {I@5}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r9.0<1;1,0>:ud    0x10:ud              {AccWrEn}
        and (16|M0)              r122.0<1>:d   r33.0<1;1,0>:d    -4:w               {Compacted}
        send.ugm (16|M0)         r102     r98     null:0  0x0            0x08803580           {A@4,$1} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r8.0<1;1,0>:ud    0x20:ud              {AccWrEn,Compacted}
        add (8|M0)               r83.1<2>:ud   r14.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M0)               r83.0<2>:d    r12.0<1;1,0>:d                  
        and (16|M0)   (eq)f0.0   null<1>:d     r19.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r17.0<1>:ud   r9.0<1;1,0>:ud    0x20:ud              {AccWrEn}
        add (8|M8)               r85.1<2>:ud   r15.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@7}
        mov (8|M8)               r85.0<2>:d    r13.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.1   null<1>:d     r33.0<1;1,0>:d    2:w              
        mov (8|M8)               r21.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r8.0<1;1,0>:ud    0x30:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r90      r83     null:0  0x0            0x08803580           {A@4,$2} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r110.1<2>:ud  r18.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r112.1<2>:ud  r21.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r9.0<1;1,0>:ud    0x30:ud              {AccWrEn}
        mov (8|M0)               r110.0<2>:d   r16.0<1;1,0>:d                  
        mov (8|M8)               r112.0<2>:d   r17.0<1;1,0>:d                  
        add (16|M0)              r226.0<1>:d   r226.0<1;1,0>:d   16:w               {Compacted}
        mov (8|M8)               r27.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r28.0<1>:ud   r24.0<1;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r114     r110    null:0  0x0            0x08803580           {A@4,$3} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r127.1<2>:ud  r26.0<1;1,0>:ud   r10.0<1;1,0>:ud  {Compacted}
        add (8|M8)               r129.1<2>:ud  r27.0<1;1,0>:ud   r11.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M0)               r30.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r29.0<1>:ud   r25.0<1;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r127.0<2>:d   r22.0<1;1,0>:d                  
        mov (8|M8)               r129.0<2>:d   r23.0<1;1,0>:d                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r226.0<1;1,0>:ud  r57.1<0;1,0>:ud 
        mov (8|M8)               r35.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r36.0<1>:ud   r57.5<0;1,0>:ud   r31.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r59.1<2>:ud   r30.0<1;0>:ud     r48.0<1;0>:ud     r57.4<0>:ud      {I@7}
        mov (8|M0)               r59.0<2>:d    r28.0<1;1,0>:d                  
        send.ugm (16|M0)         r134     r127    null:0  0x0            0x08803580           {A@6,$4} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r40.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r37.0<1>:ud   r57.5<0;1,0>:ud   r32.0<1;1,0>:ud  {AccWrEn}
        add3 (8|M8)              r61.1<2>:ud   r35.0<1;0>:ud     r49.0<1;0>:ud     r57.4<0>:ud      {I@6}
        mov (8|M8)               r61.0<2>:d    r29.0<1;1,0>:d                  
        add (8|M0)               r142.1<2>:ud  r40.0<1;1,0>:ud   r57.6<0;1,0>:ud  {I@4}
        mov (8|M8)               r41.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r42.0<1>:ud   r38.0<1;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r67      r59     null:0  0x0            0x08803580           {A@4,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r142.0<2>:d   r36.0<1;1,0>:d                  
        add (8|M8)               r144.1<2>:ud  r41.0<1;1,0>:ud   r57.6<0;1,0>:ud  {I@3}
        mov (8|M0)               r46.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r43.0<1>:ud   r39.0<1;1,0>:ud   r57.3<0;1,0>:ud  {AccWrEn}
        mov (8|M8)               r144.0<2>:d   r37.0<1;1,0>:d                  
        add3 (8|M0)              r63.1<2>:ud   r46.0<1;0>:ud     r52.0<1;0>:ud     r57.4<0>:ud      {I@3}
        mov (8|M8)               r58.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r63.0<2>:d    r42.0<1;1,0>:d                  
        addc (8|M0)              r124.0<1>:ud  r57.5<0;1,0>:ud   r122.0<1;1,0>:ud {AccWrEn,Compacted}
        send.ugm (16|M0)         r150     r142    null:0  0x0            0x08200580           {A@5,$6} // wr:4+0, rd:2; load.ugm.d32.a64
        add3 (8|M8)              r65.1<2>:ud   r58.0<1;0>:ud     r53.0<1;0>:ud     r57.4<0>:ud      {I@3}
        mov (8|M8)               r65.0<2>:d    r43.0<1;1,0>:d                  
        mov (8|M0)               r126.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r125.0<1>:ud  r57.5<0;1,0>:ud   r123.0<1;1,0>:ud {AccWrEn}
        send.ugm (16|M0)         r75      r63     null:0  0x0            0x08803580           {A@3,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M8)               r131.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r146.1<2>:ud  r126.0<1;1,0>:ud  r57.6<0;1,0>:ud  {I@3}
        mov (8|M0)               r146.0<2>:d   r124.0<1;1,0>:d                 
        add (8|M8)               r148.1<2>:ud  r131.0<1;1,0>:ud  r57.6<0;1,0>:ud  {I@3}
        mov (8|M8)               r148.0<2>:d   r125.0<1;1,0>:d                 
        send.ugm (16|M0)         r152     r146    null:0  0x0            0x08200580           {A@1,$8} // wr:4+0, rd:2; load.ugm.d32.a64
        asr (16|M0)              r154.0<1>:d   r69.0<1;1,0>:d    24:w               {Compacted,$5.dst}
        shl (16|M0)              r156.0<1>:d   r69.0<1;1,0>:d    8:w               {Compacted}
        shl (16|M0)              r162.0<1>:d   r69.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r166.0<1>:f   r154.0<1;1,0>:d                  {Compacted,I@3}
        asr (16|M0)              r156.0<1>:d   r156.0<1;1,0>:d   24:w               {Compacted,I@2}
        asr (16|M0)              r162.0<1>:d   r162.0<1;1,0>:d   24:w               {Compacted,I@2}
        sync.nop                             null                             {Compacted,$2.dst}
        mul (16|M0)              acc0.0<1>:f   r96.0<1;1,0>:f    r166.0<1;1,0>:f  {Compacted,F@1}
        mov (16|M0)              r172.0<1>:f   r156.0<1;1,0>:d                  {Compacted,I@2}
        mov (16|M0)              r182.0<1>:f   r162.0<1;1,0>:d                  {Compacted,I@1}
        shl (16|M0)              r192.0<1>:d   r67.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r94.0<1;0>:f      r172.0<1>:f      {F@2}
        asr (16|M0)              r158.0<1>:d   r77.0<1;1,0>:d    24:w               {Compacted,$7.dst}
        shl (16|M0)              r160.0<1>:d   r77.0<1;1,0>:d    8:w               {Compacted}
        shl (16|M0)              r164.0<1>:d   r77.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r168.0<1>:f   r158.0<1;1,0>:d                  {Compacted,I@3}
        asr (16|M0)              r160.0<1>:d   r160.0<1;1,0>:d   24:w               {Compacted,I@2}
        asr (16|M0)              r164.0<1>:d   r164.0<1;1,0>:d   24:w               {Compacted,I@2}
        mul (16|M0)              acc2.0<1>:f   r96.0<1;1,0>:f    r168.0<1;1,0>:f  {Compacted,F@1}
        mov (16|M0)              r176.0<1>:f   r160.0<1;1,0>:d                  {Compacted,I@2}
        mov (16|M0)              r190.0<1>:f   r164.0<1;1,0>:d                  {Compacted,I@1}
        asr (16|M0)              r196.0<1>:d   r67.0<1;1,0>:d    24:w               {Compacted}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r94.0<1;0>:f      r176.0<1>:f      {F@2}
        mov (16|M0)              r204.0<1>:f   r69.0<4;1,0>:b                  
        shl (16|M0)              r194.0<1>:d   r75.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r198.0<1>:d   r75.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r208.0<1>:f   r77.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r92.0<1;0>:f      r182.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r92.0<1;0>:f      r190.0<1>:f      {F@5}
        shl (16|M0)              r210.0<1>:d   r67.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r212.0<1>:d   r75.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r192.0<1>:d   r192.0<1;1,0>:d   24:w               {Compacted}
        mov (16|M0)              r218.0<1>:f   r196.0<1;1,0>:d                  {Compacted,I@6}
        asr (16|M0)              r194.0<1>:d   r194.0<1;1,0>:d   24:w               {Compacted,I@5}
        mov (16|M0)              r222.0<1>:f   r198.0<1;1,0>:d                  {Compacted,I@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r204.0<1>:f      {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r90.0<1;0>:f      r208.0<1>:f      {F@6}
        asr (16|M0)              r210.0<1>:d   r210.0<1;1,0>:d   24:w               {Compacted,I@4}
        asr (16|M0)              r212.0<1>:d   r212.0<1;1,0>:d   24:w               {Compacted,I@4}
        mov (16|M0)              r4.0<1>:f     r192.0<1;1,0>:d                  {Compacted,I@4}
        mov (16|M0)              r8.0<1>:f     r194.0<1;1,0>:d                  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r108.0<1;0>:f     r218.0<1>:f      {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r108.0<1;0>:f     r222.0<1>:f      {F@6}
        mov (16|M0)              r14.0<1>:f    r210.0<1;1,0>:d                  {Compacted,I@2}
        mov (16|M0)              r22.0<1>:f    r212.0<1;1,0>:d                  {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r106.0<1;0>:f     r4.0<1>:f        {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r106.0<1;0>:f     r8.0<1>:f        {F@6}
        shl (16|M0)              r24.0<1>:d    r71.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r28.0<1>:d    r71.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r44.0<1>:f    r67.0<4;1,0>:b                  
        shl (16|M0)              r26.0<1>:d    r79.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r30.0<1>:d    r79.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r48.0<1>:f    r75.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r104.0<1;0>:f     r14.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r104.0<1;0>:f     r22.0<1>:f       {F@6}
        shl (16|M0)              r50.0<1>:d    r71.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r52.0<1>:d    r79.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    24:w               {Compacted,I@6}
        mov (16|M0)              r58.0<1>:f    r28.0<1;1,0>:d                   {Compacted,I@6}
        asr (16|M0)              r26.0<1>:d    r26.0<1;1,0>:d    24:w               {Compacted,I@5}
        mov (16|M0)              r62.0<1>:f    r30.0<1;1,0>:d                   {Compacted,I@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r102.0<1;0>:f     r44.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r102.0<1;0>:f     r48.0<1>:f       {F@6}
        asr (16|M0)              r50.0<1>:d    r50.0<1;1,0>:d    24:w               {Compacted,I@4}
        asr (16|M0)              r52.0<1>:d    r52.0<1;1,0>:d    24:w               {Compacted,I@4}
        mov (16|M0)              r84.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@4}
        mov (16|M0)              r88.0<1>:f    r26.0<1;1,0>:d                   {Compacted,I@3}
        sync.nop                             null                             {Compacted,$3.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r120.0<1;0>:f     r58.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r120.0<1;0>:f     r62.0<1>:f       {F@6}
        mov (16|M0)              r94.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@2}
        mov (16|M0)              r98.0<1>:f    r52.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r118.0<1;0>:f     r84.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r118.0<1;0>:f     r88.0<1>:f       {F@6}
        shl (16|M0)              r100.0<1>:d   r73.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r124.0<1>:f   r71.0<4;1,0>:b                  
        mov (16|M0)              r128.0<1>:f   r79.0<4;1,0>:b                   {$4.src}
        asr (16|M0)              r106.0<1>:d   r81.0<1;1,0>:d    24:w               {Compacted}
        asr (16|M0)              r104.0<1>:d   r73.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r102.0<1>:d   r81.0<1;1,0>:d    8:w               {Compacted}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r116.0<1;0>:f     r94.0<1>:f       {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r116.0<1;0>:f     r98.0<1>:f       {F@6}
        shl (16|M0)              r130.0<1>:d   r73.0<1;1,0>:d    16:w               {Compacted}
        shl (16|M0)              r132.0<1>:d   r81.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   24:w               {Compacted,I@6}
        mov (16|M0)              r154.0<1>:f   r106.0<1;1,0>:d                  {Compacted,I@6}
        sync.nop                             null                             {Compacted,$8.src}
        mov (16|M0)              r146.0<1>:f   r104.0<1;1,0>:d                  {Compacted,I@5}
        asr (16|M0)              r102.0<1>:d   r102.0<1;1,0>:d   24:w               {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r114.0<1;0>:f     r124.0<1>:f      {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r114.0<1;0>:f     r128.0<1>:f      {F@6}
        asr (16|M0)              r130.0<1>:d   r130.0<1;1,0>:d   24:w               {Compacted,I@4}
        asr (16|M0)              r132.0<1>:d   r132.0<1;1,0>:d   24:w               {Compacted,I@4}
        mov (16|M0)              r164.0<1>:f   r100.0<1;1,0>:d                  {Compacted,I@4}
        mov (16|M0)              r168.0<1>:f   r102.0<1;1,0>:d                  {Compacted,I@3}
        sync.nop                             null                             {Compacted,$4.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r140.0<1;0>:f     r146.0<1>:f      {F@5}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r140.0<1;0>:f     r154.0<1>:f     
        mov (16|M0)              r170.0<1>:uw  r150.0<2;1,0>:uw                 {$6.dst}
        mov (16|M0)              r171.0<1>:uw  r150.1<2;1,0>:uw                
        mov (16|M0)              r172.0<1>:uw  r152.0<2;1,0>:uw                 {$8.dst}
        mov (16|M0)              r173.0<1>:uw  r152.1<2;1,0>:uw                
        mov (16|M0)              r178.0<1>:f   r130.0<1;1,0>:d                  {Compacted,I@6}
        mov (16|M0)              r182.0<1>:f   r132.0<1;1,0>:d                  {Compacted,I@5}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r138.0<1;0>:f     r164.0<1>:f      {F@6}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r138.0<1;0>:f     r168.0<1>:f      {F@6}
        mov (16|M0)              r188.0<1>:f   r73.0<4;1,0>:b                  
        mov (16|M0)              r192.0<1>:f   r81.0<4;1,0>:b                  
(f0.0)  sel (16|M0)              r184.0<1>:hf  r170.0<1;1,0>:hf  r171.0<1;1,0>:hf {A@3}
(f1.1)  sel (16|M0)              r185.0<1>:hf  r172.0<1;1,0>:hf  r173.0<1;1,0>:hf {A@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r136.0<1;0>:f     r178.0<1>:f      {F@7}
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r136.0<1;0>:f     r182.0<1>:f      {F@7}
        mov (8|M0)               r202.0<1>:f   r184.0<1;1,0>:hf                 {F@4}
        mov (8|M8)               r203.0<1>:f   r184.8<1;1,0>:hf                
        mov (8|M0)               r210.0<1>:f   r185.0<1;1,0>:hf                 {F@5}
        mov (8|M8)               r211.0<1>:f   r185.8<1;1,0>:hf                
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r134.0<1;0>:f     r188.0<1>:f     
        mad (16|M0)              acc2.0<1>:f   acc2.0<1;0>:f     r134.0<1;0>:f     r192.0<1>:f     
        mad (16|M0)              r230.0<1>:f   r230.0<1;0>:f     acc0.0<1;0>:f     r202.0<1>:f      {Compacted,F@5}
        mad (16|M0)              r228.0<1>:f   r228.0<1;0>:f     acc2.0<1;0>:f     r210.0<1>:f      {Compacted,F@4}
(f1.0)  goto.b (16|M0)                       L3016                  L560                
L3016:
        join (16|M0)                         L3816                                
L3032:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r216.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r233.0<1>:f   r230.0<1;1,0>:f                  {F@2}
(W)     mov (4|M0)               r217.4<1>:ud  r230.4<1;1,0>:ud                
(W)     mov (4|M0)               r235.0<1>:f   r231.0<1;1,0>:f                 
(W)     mov (4|M0)               r232.4<1>:ud  r231.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L3400                  L3400                
L3128:
(W)     add (1|M0)               r2.2<1>:f     r233.0<0;1,0>:f   r233.1<0;1,0>:f  {F@2}
(W)     add (1|M0)               r3.0<1>:f     r233.2<0;1,0>:f   r233.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r217.4<0;1,0>:f   r217.5<0;1,0>:f  {I@3}
(W)     add (1|M0)               r6.0<1>:f     r217.6<0;1,0>:f   r217.7<0;1,0>:f 
(W)     add (1|M0)               r9.0<1>:f     r235.0<0;1,0>:f   r235.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r235.2<0;1,0>:f   r235.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r232.4<0;1,0>:f   r232.5<0;1,0>:f  {I@2}
(W)     add (1|M0)               r13.0<1>:f    r232.6<0;1,0>:f   r232.7<0;1,0>:f 
(W)     shl (1|M0)               r17.0<1>:d    r57.0<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     addc (1|M0)              r21.0<1>:ud   r17.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r20.0<1>:ud   r57.0<0;1,0>:ud   30:w              
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r24.0<2>:d    r21.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r20.0<0;0>:ud     r1.7<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r24     r16:1   0x0            0x02008584           {A@1,$9} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3400:
        join (16|M0)                         L3816                                
L3416:
(W)     or (1|M0)                r57.7<1>:d    r57.0<0;1,0>:d    1:w               {Compacted}
(W)     mov (4|M0)               r236.0<1>:f   r228.0<1;1,0>:f                 
(W)     mov (4|M0)               r233.4<1>:f   r228.4<1;1,0>:f                 
(W)     mov (4|M0)               r237.0<1>:f   r229.0<1;1,0>:f                 
(W)     mov (4|M0)               r234.4<1>:ud  r229.4<1;1,0>:ud                
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r57.7<0;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:w     r216.0<1;1,0>:w   0:w              
(~f0.1) goto (16|M0)                         L3816                  L3816                
L3536:
(W)     add (1|M0)               r2.2<1>:f     r236.0<0;1,0>:f   r236.1<0;1,0>:f  {F@3}
(W)     add (1|M0)               r3.0<1>:f     r236.2<0;1,0>:f   r236.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r233.4<0;1,0>:f   r233.5<0;1,0>:f  {F@4}
(W)     add (1|M0)               r6.0<1>:f     r233.6<0;1,0>:f   r233.7<0;1,0>:f 
(W)     add (1|M0)               r9.0<1>:f     r237.0<0;1,0>:f   r237.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r237.2<0;1,0>:f   r237.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r234.4<0;1,0>:f   r234.5<0;1,0>:f  {I@4}
(W)     add (1|M0)               r13.0<1>:f    r234.6<0;1,0>:f   r234.7<0;1,0>:f 
(W)     shl (1|M0)               r17.0<1>:d    r57.7<0;1,0>:d    2:w               {Compacted}
(W)     add (1|M0)               r4.0<1>:f     r2.2<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     addc (1|M0)              r21.0<1>:ud   r17.0<0;1,0>:ud   r1.6<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r20.0<1>:ud   r57.7<0;1,0>:ud   30:w              
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (1|M0)               r24.0<2>:d    r21.0<0;1,0>:d                   {I@3}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
(W)     add3 (1|M0)              r24.1<2>:ud   r22.0<0;0>:ud     r20.0<0;0>:ud     r1.7<0>:ud       {I@2}
(W)     send.ugm (1|M0)          null     r24     r16:1   0x0            0x02008584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L3816:
        join (16|M0)                         L3832                                
L3832:
(W)     mov (8|M0)               r255.0<1>:f   r56.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r255    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L3856:
(W)     mov (16|M0)              null<1>:ud    0xEF0C719B:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7E594765:ud                             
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
