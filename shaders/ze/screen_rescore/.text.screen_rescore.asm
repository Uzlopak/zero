// screen_rescore: exact logits of the rows within `margin` of the screen's best (port of shaders/qwen35_screen_rescore.comp; source shaders/ze/screen_rescore.cl).
// SIMD16 logical subgroup (two native SIMD8 halves); one subgroup per output row, eight rows per workgroup of 128; the 16 lanes split the row's k/16 int8 panels.
// Arguments (cross-thread payload r1, 64-bit addresses): x r1.0, weights r1.2, scales r1.4, y r1.6, screen r2.0, best r2.2 (each a dword pair), then k r2.4, n r2.5, margin r2.6.
// Register map: r105.0 row, r105.3 panels = k/16, r108 panel index q (starts at the lane id, += 16), r110 running sum, r107.3 the first product's accumulator seed,
// r26..r98 activation and weight words of the panel, r18 FP16 scale pair, acc0 the dot-product accumulator of the mad chain.
// Prologue: read the per-thread payload with one block load.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x021842FD           {A@1,$0} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r104.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
// row = group_id * 8 + subgroup id; rows >= n exit.
        sync.nop                             null                             {Compacted,$0.dst}
(W)     shl (1|M0)               r2.7<1>:d     r104.1<0;1,0>:d   3:w               {A@1}
(W)     add (1|M0)               r105.0<1>:d   r104.8<0;1,0>:ub  r2.7<0;1,0>:d    {I@1}
(W)     cmp (16|M0)   (lt)f0.1   null<1>:d     r105.0<0;1,0>:ud  r2.5<0;1,0>:ud   {I@1}
(~f0.1) goto (16|M0)                         L2792                  L2792                
L176:
(W)     mov (2|M0)               r3.0<1>:ud    r2.2<1;1,0>:ud                  
(W)     mov (8|M0)               r106.0<1>:w   0x76543210:v                              
// send: scalar load of best[0], the screen's argmax (or -1).
(W)     send.ugm (1|M0)          r107     r3      null:0  0x0            0x02108580           {A@2,$1} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (8|M0)               r106.8<1>:w   r106.0<1;1,0>:w   8:w               {I@1}
// pick < 0: no finite screen score, the row is masked.
(W)     cmp (16|M0)   (lt)f0.0   null<1>:d     r107.0<0;1,0>:d   0:w               {Compacted,$1.dst}
(f0.0)  goto (16|M0)                         L488                  L488                
L264:
(W)     shl (1|M0)               r105.1<1>:d   r105.0<0;1,0>:d   2:w               {Compacted}
(W)     shl (1|M0)               r4.0<1>:d     r107.0<0;1,0>:d   2:w               {Compacted}
(W)     addc (1|M0)              r3.0<1>:ud    r105.1<0;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r10.0<1>:ud   r107.0<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r4.0<0;1,0>:ud    r2.0<0;1,0>:ud   {AccWrEn,I@4}
(W)     shr (1|M0)               r105.2<1>:ud  r105.0<0;1,0>:ud  30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r7.0<0;1,0>:f                    {Compacted,I@3}
(W)     add3 (1|M0)              r12.1<2>:ud   r11.0<0;0>:ud     r10.0<0;0>:ud     r2.1<0>:ud       {I@1}
(W)     mov (1|M0)               r14.0<2>:f    r3.0<0;1,0>:f                    {Compacted}
// send: scalar loads of screen[pick] and screen[row] (r13/r15).
(W)     send.ugm (1|M0)          r13      r12     null:0  0x0            0x02108580           {A@1,$2} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add3 (1|M0)              r14.1<2>:ud   r6.0<0;0>:ud      r105.2<0;0>:ud    r2.1<0>:ud      
(W)     send.ugm (1|M0)          r15      r14     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r16.0<1>:f    r13.0<0;1,0>:f    -r2.6<0;1,0>:f   {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$3.dst}
// keep the row iff screen[row] >= screen[pick] - margin; otherwise fall through to the masked store.
(W)     cmp (16|M0)   (ge)f1.1   null<1>:f     r15.0<0;1,0>:f    r16.0<0;1,0>:f   {F@1}
(f1.1)  goto (16|M0)                         L488                  L648                
L488:
        join (16|M0)                         L648                                
L504:
// Masked row: lane 0 stores y[row] = -inf (0xff800000).
        cmp (16|M0)   (eq)f1.0   null<1>:w     r106.0<1;1,0>:w   0:w              
(~f1.0) goto (16|M0)                         L648                  L2792                
L536:
(W)     shl (1|M0)               r2.7<1>:d     r105.0<0;1,0>:d   2:w               {Compacted}
(W)     shr (1|M0)               r4.0<1>:ud    r105.0<0;1,0>:ud  30:w              
(W)     addc (1|M0)              r5.0<1>:ud    r2.7<0;1,0>:ud    r1.6<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r9.0<1>:f     -inf:f                               {Compacted}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r8.0<2>:f     r5.0<0;1,0>:f                    {Compacted,I@2}
(W)     add3 (1|M0)              r8.1<2>:ud    r6.0<0;0>:ud      r4.0<0;0>:ud      r1.7<0>:ud       {I@1}
// send: store of -inf for the masked row.
(W)     send.ugm (1|M0)          null     r8      r9:1    0x0            0x02008584           {A@1,$4} // wr:1+1, rd:0; store.ugm.d32x1t.a64
        goto (16|M0)                         L648                  L2792                
L648:
        join (16|M0)                         L2792                                
// Exact path: panels = k / 16; sum = 0; lanes with q >= panels skip the loop.
L664:
(W)     shr (1|M0)               r105.3<1>:ud  r2.4<0;1,0>:ud    4:w              
        mov (16|M0)              r108.0<1>:d   r106.0<1;1,0>:uw                
        cmp (16|M0)   (gt)f0.1   null<1>:d     r105.3<0;1,0>:ud  r108.0<1;1,0>:ud {I@1}
(f0.1)  goto (16|M0)                         L760                  L760                
L728:
        mov (16|M0)              r110.0<1>:ud  0x0:ud                             
        goto (16|M0)                         L760                  L2424                
L760:
        join (16|M0)                         L2424                                
L776:
(W)     mul (1|M0)               acc0.0<1>:d   r105.0<0;1,0>:d   r105.6<0;1,0>:uw {Compacted}
        mov (16|M0)              r110.0<1>:f   0.0:f                               {Compacted,I@4}
(W)     mov (1|M0)               r105.4<1>:d   r1.2<0;1,0>:d                   
(W)     mov (1|M0)               r105.5<1>:d   r1.3<0;1,0>:d                   
(W)     mov (1|M0)               r105.6<1>:d   r1.0<0;1,0>:d                   
(W)     mov (1|M0)               r107.1<1>:f   r1.1<0;1,0>:f                    {Compacted}
(W)     mov (1|M0)               r105.7<1>:d   r1.4<0;1,0>:d                   
(W)     mov (1|M0)               r107.2<1>:d   r1.5<0;1,0>:d                   
(W)     mov (1|M0)               r107.3<1>:f   0.0:f                               {Compacted}
(W)     mach (1|M0)              r112.0<1>:d   r105.0<0;1,0>:d   r105.3<0;1,0>:d  {Compacted}
L896:
        add (16|M0)              r3.0<1>:d     r112.0<0;1,0>:d   r108.0<1;1,0>:d  {Compacted,I@1}
        sync.nop                             null                             {Compacted,$4.src}
        shl (16|M0)              r8.0<1>:d     r3.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        shl (16|M0)              r12.0<1>:d    r108.0<1;1,0>:d   2:w               {Compacted}
        addc (8|M0)              r14.0<1>:ud   r10.0<1;1,0>:ud   r105.4<0;1,0>:ud {AccWrEn,Compacted,I@2}
        shl (16|M0)              r19.0<1>:d    r12.0<1;1,0>:d    4:w               {Compacted,I@2}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r11.0<1;1,0>:ud   r105.4<0;1,0>:ud {AccWrEn}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        shr (16|M0)              r24.0<1>:ud   r12.0<1;1,0>:ud   28:w              
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r19.0<1;1,0>:ud   r105.6<0;1,0>:ud {AccWrEn,Compacted,I@6}
        add3 (8|M0)              r28.1<2>:ud   r18.0<1;0>:ud     r8.0<1;0>:ud      r105.5<0>:ud     {I@4}
        add3 (8|M8)              r30.1<2>:ud   r22.0<1;0>:ud     r9.0<1;0>:ud      r105.5<0>:ud     {I@3}
        mov (8|M0)               r28.0<2>:d    r14.0<1;1,0>:d                  
        add3 (8|M0)              r32.0<1>:ud   acc0.0<1;0>:ud    r24.0<1;0>:ud     r107.1<0>:ud     {F@2}
        mov (8|M8)               r30.0<2>:d    r15.0<1;1,0>:d                  
        addc (8|M8)              r27.0<1>:ud   r20.0<1;1,0>:ud   r105.6<0;1,0>:ud {AccWrEn}
// Loop body: q = lane, lane+16, ...; panel = row * panels + q. Each send loads 8 registers of the panel's four weight words and four activation float4s (16 floats of x).
        send.ugm (16|M0)         r34      r28     null:0  0x0            0x08803580           {A@2,$5} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add3 (8|M8)              r33.0<1>:ud   acc0.0<1;0>:ud    r25.0<1;0>:ud     r107.1<0>:ud    
        mov (8|M0)               r42.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r44.0<2>:d    r27.0<1;1,0>:d                   {I@3}
        mov (8|M0)               r42.1<2>:d    r32.0<1;1,0>:d                  
        mov (8|M8)               r44.1<2>:d    r33.0<1;1,0>:d                   {I@4}
        addc (8|M0)              r54.0<1>:ud   r26.0<1;1,0>:ud   0x10:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r46      r42     null:0  0x0            0x08803580           {A@2,$6} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r56.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r55.0<1>:ud   r27.0<1;1,0>:ud   0x10:ud              {AccWrEn}
        add (8|M0)               r58.1<2>:ud   r56.0<1;1,0>:ud   r32.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r57.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r58.0<2>:d    r54.0<1;1,0>:d                  
        add (8|M8)               r60.1<2>:ud   r57.0<1;1,0>:ud   r33.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r60.0<2>:d    r55.0<1;1,0>:d                  
        addc (8|M0)              r70.0<1>:ud   r26.0<1;1,0>:ud   0x20:ud              {AccWrEn,Compacted}
        send.ugm (16|M0)         r62      r58     null:0  0x0            0x08803580           {A@2,$7} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r72.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r71.0<1>:ud   r27.0<1;1,0>:ud   0x20:ud              {AccWrEn}
        add (8|M0)               r74.1<2>:ud   r72.0<1;1,0>:ud   r32.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r73.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r74.0<2>:d    r70.0<1;1,0>:d                  
        addc (8|M0)              r78.0<1>:ud   r26.0<1;1,0>:ud   0x30:ud              {AccWrEn,Compacted}
        add (8|M8)               r76.1<2>:ud   r73.0<1;1,0>:ud   r33.0<1;1,0>:ud  {Compacted,I@3}
        mov (8|M8)               r76.0<2>:d    r71.0<1;1,0>:d                  
        and (16|M0)              r91.0<1>:d    r3.0<1;1,0>:d     -4:w               {Compacted}
        send.ugm (16|M0)         r82      r74     null:0  0x0            0x08803580           {A@2,$8} // wr:4+0, rd:8; load.ugm.d32x4.a64
        mov (8|M0)               r90.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r79.0<1>:ud   r27.0<1;1,0>:ud   0x30:ud              {AccWrEn}
        add (8|M0)               r97.1<2>:ud   r90.0<1;1,0>:ud   r32.0<1;1,0>:ud  {Compacted,I@2}
        mov (8|M8)               r93.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r94.0<1>:ud   r105.7<0;1,0>:ud  r91.0<1;1,0>:ud  {AccWrEn,Compacted}
        mov (8|M0)               r97.0<2>:d    r78.0<1;1,0>:d                  
        mov (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r95.0<1>:ud   r105.7<0;1,0>:ud  r92.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r99.1<2>:ud   r93.0<1;1,0>:ud   r33.0<1;1,0>:ud  {Compacted,I@5}
        mov (8|M8)               r99.0<2>:d    r79.0<1;1,0>:d                  
        mov (8|M8)               r101.0<1>:ud  acc0.0<1;1,0>:ud                 {Compacted}
        send.ugm (16|M0)         r6       r97     null:0  0x0            0x08803580           {A@2,$9} // wr:4+0, rd:8; load.ugm.d32x4.a64
        add (8|M0)               r14.1<2>:ud   r96.0<1;1,0>:ud   r107.2<0;1,0>:ud
        add (8|M8)               r16.1<2>:ud   r101.0<1;1,0>:ud  r107.2<0;1,0>:ud {I@2}
        mov (8|M0)               r14.0<2>:d    r94.0<1;1,0>:d                  
        mov (8|M8)               r16.0<2>:d    r95.0<1;1,0>:d                  
        and (16|M0)   (eq)f1.1   null<1>:d     r3.0<1;1,0>:d     2:w              
// send: the panel's FP16 scale pair q8_scales[panel/4]; the half chosen by block&1 is picked by the sel below.
        send.ugm (16|M0)         r18      r14     null:0  0x0            0x08200580           {A@2,$10} // wr:4+0, rd:2; load.ugm.d32.a64
        shl (16|M0)              r20.0<1>:d    r34.0<1;1,0>:d    8:w               {Compacted,$5.dst}
        asr (16|M0)              r22.0<1>:d    r34.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r24.0<1>:d    r34.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r22.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r24.0<1>:d    r24.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r32.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$6.dst}
// product = fma chain over the panel's 16 values in the order Vulkan emits: for each of the four words, bytes 3,2,1,0 (sign-extended, converted to float) times x.w,x.z,x.y,x.x,
// each mad adding into the running product held in acc0 (sixteen mad instructions).
        mad (16|M0)              acc0.0<1>:f   r107.3<0;0>:f     r52.0<1;0>:f      r26.0<1>:f       {Compacted,F@2}
        mov (16|M0)              r54.0<1>:f    r24.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r50.0<1;0>:f      r32.0<1>:f       {F@3}
        shl (16|M0)              r56.0<1>:d    r36.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r58.0<1>:d    r36.0<1;1,0>:d    24:w               {Compacted,$7.src}
        mov (16|M0)              r72.0<1>:f    r34.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r48.0<1;0>:f      r54.0<1>:f       {F@3}
        shl (16|M0)              r74.0<1>:d    r36.0<1;1,0>:d    16:w               {Compacted,$8.src}
        asr (16|M0)              r56.0<1>:d    r56.0<1;1,0>:d    24:w               {Compacted,I@3}
        mov (16|M0)              r78.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r46.0<1;0>:f      r72.0<1>:f       {F@3}
        asr (16|M0)              r74.0<1>:d    r74.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r92.0<1>:f    r56.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$7.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r68.0<1;0>:f      r78.0<1>:f       {F@3}
        sync.nop                             null                             {Compacted,$9.src}
        mov (16|M0)              r98.0<1>:f    r74.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r66.0<1;0>:f      r92.0<1>:f       {F@3}
        shl (16|M0)              r100.0<1>:d   r38.0<1;1,0>:d    8:w               {Compacted}
        asr (16|M0)              r102.0<1>:d   r38.0<1;1,0>:d    24:w               {Compacted}
        mov (16|M0)              r16.0<1>:f    r36.0<4;1,0>:b                   {$10.src}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r64.0<1;0>:f      r98.0<1>:f       {F@3}
        shl (16|M0)              r20.0<1>:d    r38.0<1;1,0>:d    16:w               {Compacted}
        asr (16|M0)              r100.0<1>:d   r100.0<1;1,0>:d   24:w               {Compacted,I@3}
        mov (16|M0)              r26.0<1>:f    r102.0<1;1,0>:d                  {Compacted,I@3}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r62.0<1;0>:f      r16.0<1>:f       {F@3}
        asr (16|M0)              r20.0<1>:d    r20.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r32.0<1>:f    r100.0<1;1,0>:d                  {Compacted,I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r88.0<1;0>:f      r26.0<1>:f       {F@3}
        mov (16|M0)              r46.0<1>:f    r20.0<1;1,0>:d                   {Compacted,I@1}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r86.0<1;0>:f      r32.0<1>:f       {F@3}
        asr (16|M0)              r50.0<1>:d    r40.0<1;1,0>:d    24:w               {Compacted}
        shl (16|M0)              r48.0<1>:d    r40.0<1;1,0>:d    8:w               {Compacted}
        mov (16|M0)              r56.0<1>:f    r38.0<4;1,0>:b                  
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r84.0<1;0>:f      r46.0<1>:f       {F@3}
        shl (16|M0)              r58.0<1>:d    r40.0<1;1,0>:d    16:w               {Compacted}
        mov (16|M0)              r62.0<1>:f    r50.0<1;1,0>:d                   {Compacted,I@3}
        asr (16|M0)              r48.0<1>:d    r48.0<1;1,0>:d    24:w               {Compacted,I@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r82.0<1;0>:f      r56.0<1>:f       {F@3}
        asr (16|M0)              r58.0<1>:d    r58.0<1;1,0>:d    24:w               {Compacted,I@2}
        mov (16|M0)              r72.0<1>:f    r48.0<1;1,0>:d                   {Compacted,I@2}
        sync.nop                             null                             {Compacted,$9.dst}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r12.0<1;0>:f      r62.0<1>:f       {F@3}
        add (16|M0)              r108.0<1>:d   r108.0<1;1,0>:d   16:w               {Compacted}
        mov (16|M0)              r80.0<1>:uw   r18.0<2;1,0>:uw                  {$10.dst}
        mov (16|M0)              r81.0<1>:uw   r18.1<2;1,0>:uw                 
        mov (16|M0)              r78.0<1>:f    r58.0<1;1,0>:d                   {Compacted,I@4}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r10.0<1;0>:f      r72.0<1>:f       {F@3}
        mov (16|M0)              r84.0<1>:f    r40.0<4;1,0>:b                  
        cmp (16|M0)   (lt)f1.0   null<1>:d     r108.0<1;1,0>:ud  r105.3<0;1,0>:ud {I@3}
(f1.1)  sel (16|M0)              r86.0<1>:hf   r80.0<1;1,0>:hf   r81.0<1;1,0>:hf  {A@2}
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r8.0<1;0>:f       r78.0<1>:f       {F@4}
        mov (8|M0)               r94.0<1>:f    r86.0<1;1,0>:hf                  {F@2}
        mov (8|M8)               r95.0<1>:f    r86.8<1;1,0>:hf                 
        mad (16|M0)              acc0.0<1>:f   acc0.0<1;0>:f     r6.0<1;0>:f       r84.0<1>:f      
// sum = fma(product, scale, sum).
        mad (16|M0)              r110.0<1>:f   r110.0<1;0>:f     acc0.0<1;0>:f     r94.0<1>:f       {Compacted,F@2}
// Next panel while q < panels.
(f1.0)  goto.b (16|M0)                       L2424                  L896                
L2424:
        join (16|M0)                         L2792                                
L2440:
// Subgroup reduction in the Vulkan subgroup-16 order: ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), plus ((a8+a9)+(a10+a11)) + ((a12+a13)+(a14+a15)); lane 0 then stores y[row].
        cmp (16|M0)   (eq)f0.0   null<1>:w     r106.0<1;1,0>:w   0:w              
(W)     mov (4|M0)               r113.0<1>:f   r110.0<1;1,0>:f                  {F@1}
(W)     mov (4|M0)               r107.4<1>:ud  r110.4<1;1,0>:ud                
(W)     mov (4|M0)               r114.0<1>:f   r111.0<1;1,0>:f                 
(W)     mov (4|M0)               r112.4<1>:ud  r111.4<1;1,0>:ud                
(~f0.0) goto (16|M0)                         L2792                  L2792                
L2536:
(W)     add (1|M0)               r2.7<1>:f     r113.0<0;1,0>:f   r113.1<0;1,0>:f  {F@2}
(W)     add (1|M0)               r3.0<1>:f     r113.2<0;1,0>:f   r113.3<0;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r107.4<0;1,0>:f   r107.5<0;1,0>:f  {I@3}
(W)     add (1|M0)               r6.0<1>:f     r107.6<0;1,0>:f   r107.7<0;1,0>:f 
        sync.nop                             null                             {Compacted,$4.src}
(W)     add (1|M0)               r9.0<1>:f     r114.0<0;1,0>:f   r114.1<0;1,0>:f  {Compacted,F@5}
(W)     add (1|M0)               r10.0<1>:f    r114.2<0;1,0>:f   r114.3<0;1,0>:f 
(W)     add (1|M0)               r12.0<1>:f    r112.4<0;1,0>:f   r112.5<0;1,0>:f  {I@2}
(W)     add (1|M0)               r13.0<1>:f    r112.6<0;1,0>:f   r112.7<0;1,0>:f 
(W)     addc (1|M0)              r17.0<1>:ud   r105.1<0;1,0>:ud  r1.6<0;1,0>:ud   {AccWrEn}
(W)     add (1|M0)               r4.0<1>:f     r2.7<0;1,0>:f     r3.0<0;1,0>:f    {Compacted,F@7}
(W)     add (1|M0)               r7.0<1>:f     r5.0<0;1,0>:f     r6.0<0;1,0>:f    {Compacted,F@6}
(W)     add (1|M0)               r11.0<1>:f    r9.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@5}
(W)     add (1|M0)               r14.0<1>:f    r12.0<0;1,0>:f    r13.0<0;1,0>:f   {Compacted,F@4}
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r8.0<1>:f     r4.0<0;1,0>:f     r7.0<0;1,0>:f    {Compacted,F@3}
(W)     add (1|M0)               r15.0<1>:f    r11.0<0;1,0>:f    r14.0<0;1,0>:f   {Compacted,F@2}
(W)     mov (1|M0)               r22.0<2>:d    r17.0<0;1,0>:d                   {I@2}
(W)     add3 (1|M0)              r22.1<2>:ud   r20.0<0;0>:ud     r105.2<0;0>:ud    r1.7<0>:ud       {I@2}
(W)     add (1|M0)               r16.0<1>:f    r8.0<0;1,0>:f     r15.0<0;1,0>:f   {Compacted,F@1}
// send: lane 0 stores the row's logit y[row].
(W)     send.ugm (1|M0)          null     r22     r16:1   0x0            0x02008584           {A@1,$11} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L2792:
        join (16|M0)                         L2808                                
// Exit: end of thread.
L2808:
(W)     mov (8|M0)               r127.0<1>:f   r104.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L2832:
(W)     mov (16|M0)              null<1>:ud    0x9B7554E9:ud                             
(W)     mov (16|M0)              null<1>:ud    0x56893DC:ud                             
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
