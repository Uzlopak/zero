// hc_up_mix_batch(x, weights, residual, w, norms, mixed, m, width, xstride): hc_up_q6k_batch with hc_mix folded in.
// gate[t][s][c] = dot(Q6_K row s * width + c, x + t * xstride), k = 256, in FP32 and hc_up_q6k_batch's order; then
// mixed[t][c] = mean over s of normed * sigmoid(gate) in hc_mix's order, normed = (residual[t][s][c] * norms[t][s]) *
// w[s][c] rebuilt as hc_norm writes it. Native SIMD8, 16 subgroups of 8: subgroup g takes stream g / 4, channels
// c0 + 8 (g % 4) + lane of the group's 32 (lane = row), and eight tokens; each lane decodes its row once, a token's
// activations are loaded eight at a time into one register and value j is read from lane j as a scalar operand.
// The gates meet in SLM gates[8 tokens][4 streams][32]. Grid (width / 32, m / 8). Baseline ../hc_up_mix_batch.cl.
// Registers: r4.0:1 x, r4.2:3 weights, r4.4:5 residual, r4.6:7 w, r5.0:1 norms, r5.2:3 mixed, r5.4 m, r5.5 width,
// r5.6 xstride; r116/r115 = the row's block, r117.3 = c0, r117.4 = live tokens, r105..r112 = the eight tokens' sums.
// Prologue block reads: local ids, then the arguments.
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
(W)     mov (8|M0)               r93.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
// Row = (g / 4) * width + c0 + 8 (g % 4) + lane; live = min(m - token, 8); block = weights + 212 * row.
(W)     shl (1|M0)               r2.0<1>:d     r93.8<0;1,0>:ub   3:w               {A@1}
(W)     shr (1|M0)               r117.2<1>:ud  r93.8<0;1,0>:ub   2:w              
        mov (8|M0)               r6.0<1>:w     0x76543210:v                              
        sync.nop                             null                             {Compacted,$1.dst}
(W)     and (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     24:w               {Compacted,I@3}
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mul (1|M0)               acc0.0<1>:d   r117.2<0;1,0>:d   r5.10<0;1,0>:uw  {I@3}
(W)     shl (1|M0)               r117.3<1>:d   r93.1<0;1,0>:d    5:w              
        add (8|M0)               r126.0<1>:d   r3.0<0;1,0>:d     r6.0<1;1,0>:w    {I@3}
(W)     mach (1|M0)              r8.0<1>:d     r117.2<0;1,0>:d   r5.5<0;1,0>:d   
(W)     shl (1|M0)               r117.1<1>:d   r93.6<0;1,0>:d    3:w              
        add3 (8|M0)              r7.0<1>:d     r8.0<0;0>:d       r117.3<0;0>:d     r126.0<1>:d      {I@2}
(W)     add (1|M0)               r5.7<1>:d     r5.4<0;1,0>:d     -r117.1<0;1,0>:d {I@2}
        mul (8|M0)               acc0.0<1>:ud  r7.0<1;1,0>:ud    0xD4:uw              {I@2}
        mach (8|M0)              r11.0<1>:ud   r7.0<1;1,0>:ud    0xD4:ud              {AccWrEn,Compacted}
(W)     sel (1|M0)    (lt)f0.0   r117.4<1>:ud  r5.7<0;1,0>:ud    0x8:uw              {I@3}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     add (1|M0)               r7.0<1>:d     r117.4<0;1,0>:d   -1:w               {Compacted,I@2}
        addc (8|M0)              r116.0<1>:ud  r10.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     sel (1|M0)    (lt)f0.0   r14.0<1>:ud   r7.0<0;1,0>:ud    0x3:uw              {I@2}
        add3 (8|M0)              r115.0<1>:ud  acc0.0<1;0>:ud    r11.0<1;0>:ud     r4.3<0>:ud      
        addc (8|M0)              r9.0<1>:ud    r116.0<1;1,0>:ud  0xD0:ud              {AccWrEn,Compacted,I@3}
(W)     or (1|M0)                r15.0<1>:d    r117.1<0;1,0>:d   r14.0<0;1,0>:d   {Compacted,I@3}
        mov (8|M0)               r2.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r123.0<1>:ud  r116.0<1;1,0>:ud  0xC0:ud              {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r2.0<1;1,0>:ud    r115.0<1;1,0>:ud {Compacted,I@2}
        mov (8|M0)               r12.0<2>:d    r9.0<1;1,0>:d                   
(W)     cmp (1|M0)    (ne)f0.1   r2.0<1>:d     r7.0<0;1,0>:d     0:w              
// Load the row's d (half at byte 208).
        send.ugm (8|M0)          r3       r12     null:0  0x0            0x04100B80           {A@2,$3} // wr:2+0, rd:1; load.ugm.d16u32.a64
        add (8|M0)               r122.0<1>:ud  acc0.0<1;1,0>:ud  r115.0<1;1,0>:ud
        addc (8|M0)              r121.0<1>:ud  r116.0<1;1,0>:ud  0x80:ud              {AccWrEn,Compacted}
(W)     mov (1|M0)               r5.7<1>:d     -r2.0<0;1,0>:d                   {I@3}
        add (8|M0)               r120.0<1>:ud  acc0.0<1;1,0>:ud  r115.0<1;1,0>:ud
(W)     mul (1|M0)               acc0.0<1>:ud  r117.1<0;1,0>:ud  r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r9.0<1>:ud    r117.1<0;1,0>:ud  r5.6<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r7.0<0;1,0>:ud    0x4:uw             
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r114.4<1>:d   r4.0<0;1,0>:d                   
(W)     shl (1|M0)               r114.2<1>:d   r8.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r114.3<1>:d   r4.1<0;1,0>:d                   
        mov (8|M0)               r112.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r111.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r110.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r109.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r107.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r106.0<1>:f   0.0:f                               {Compacted}
        mov (8|M0)               r105.0<1>:f   0.0:f                               {Compacted}
(W)     mov (1|M0)               r114.5<1>:d   0:w                              
        mov (8|M0)               r6.0<1>:uw    r3.0<2;1,0>:uw                   {$3.dst}
(W)     or (1|M0)                r3.0<1>:d     r5.7<0;1,0>:d     r117.1<0;1,0>:d 
        mov (8|M0)               r94.0<1>:f    r6.0<1;1,0>:hf                   {I@2}
(W)     sel (1|M0)    (lt)f0.0   r6.0<1>:ud    r7.0<0;1,0>:ud    0x2:uw              {F@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r11.0<1>:ud   r3.0<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r7.1<1>:d     r117.1<0;1,0>:d   r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r7.1<0;1,0>:ud    r5.12<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r13.0<1>:ud   r7.1<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     or (1|M0)                r3.0<1>:d     r117.1<0;1,0>:d   r2.0<0;1,0>:d    {Compacted}
(W)     mov (1|M0)               r12.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r15.0<0;1,0>:ud   r5.12<0;1,0>:uw 
(W)     mach (1|M0)              r17.0<1>:ud   r15.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r5.7<1>:ud    r7.0<0;1,0>:ud    0x5:uw             
(W)     mov (1|M0)               r16.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@6}
(W)     or (1|M0)                r6.0<1>:d     r117.1<0;1,0>:d   r5.7<0;1,0>:d    {I@3}
(W)     mach (1|M0)              r19.0<1>:ud   r3.0<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r7.1<1>:ud    r7.0<0;1,0>:ud    0x6:uw             
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r6.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@4}
(W)     or (1|M0)                r14.0<1>:d    r117.1<0;1,0>:d   r7.1<0;1,0>:d    {I@3}
(W)     mach (1|M0)              r21.0<1>:ud   r6.0<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     sel (1|M0)    (lt)f0.0   r2.0<1>:ud    r7.0<0;1,0>:ud    0x7:uw             
(W)     mov (1|M0)               r20.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r14.0<0;1,0>:ud   r5.12<0;1,0>:uw  {I@4}
(W)     or (1|M0)                r3.0<1>:d     r117.1<0;1,0>:d   r2.0<0;1,0>:d    {Compacted,I@3}
(W)     mach (1|M0)              r23.0<1>:ud   r14.0<0;1,0>:ud   r5.6<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r3.1<1>:d     r13.0<0;1,0>:d    2:w               {Compacted}
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r3.0<0;1,0>:ud    r5.12<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r25.0<1>:ud   r3.0<0;1,0>:ud    r5.6<0;1,0>:ud   {AccWrEn}
(W)     shr (1|M0)               r5.7<1>:ud    r8.0<0;1,0>:ud    30:w              
(W)     shl (1|M0)               r6.0<1>:d     r9.0<0;1,0>:d     2:w               {Compacted}
(W)     shr (1|M0)               r7.0<1>:ud    r10.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r2.0<1>:d     r11.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r3.0<1>:ud    r12.0<0;1,0>:ud   30:w              
(W)     mov (1|M0)               r24.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r21.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r14.0<1>:ud   r16.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r8.0<1>:d     r17.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r7.1<1>:d     r25.0<0;1,0>:d    2:w               {Compacted,I@7}
(W)     or (1|M0)                r114.1<1>:d   r6.0<0;1,0>:d     r5.7<0;1,0>:d    {I@7}
(W)     or (1|M0)                r113.7<1>:d   r2.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@7}
(W)     or (1|M0)                r113.5<1>:d   r3.1<0;1,0>:d     r3.0<0;1,0>:d    {I@7}
(W)     shr (1|M0)               r5.7<1>:ud    r18.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r6.0<1>:d     r19.0<0;1,0>:d    2:w               {Compacted}
(W)     shr (1|M0)               r2.0<1>:ud    r20.0<0;1,0>:ud   30:w              
(W)     shr (1|M0)               r7.0<1>:ud    r24.0<0;1,0>:ud   30:w               {I@7}
(W)     shr (1|M0)               r3.0<1>:ud    r22.0<0;1,0>:ud   30:w              
(W)     shl (1|M0)               r3.1<1>:d     r23.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r114.0<1>:d   r10.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r113.6<1>:d   r12.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r113.4<1>:d   r16.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r113.2<1>:d   r18.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r113.0<1>:d   r20.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r95.6<1>:d    r22.0<0;1,0>:d    2:w               {Compacted}
(W)     shl (1|M0)               r95.4<1>:d    r24.0<0;1,0>:d    2:w               {Compacted}
(W)     or (1|M0)                r113.3<1>:d   r8.0<0;1,0>:d     r14.0<0;1,0>:d   {Compacted}
(W)     or (1|M0)                r113.1<1>:d   r6.0<0;1,0>:d     r5.7<0;1,0>:d   
(W)     or (1|M0)                r95.7<1>:d    r2.1<0;1,0>:d     r2.0<0;1,0>:d   
(W)     or (1|M0)                r95.3<1>:d    r7.1<0;1,0>:d     r7.0<0;1,0>:d   
(W)     or (1|M0)                r95.5<1>:d    r3.1<0;1,0>:d     r3.0<0;1,0>:d   
// Loop over the block's halves h: 128 values each.
L1712:
(W)     shl (1|M0)               r2.0<1>:d     r114.5<0;1,0>:d   3:w               {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r114.5<0;1,0>:d   6:w              
        addc (8|M0)              r3.0<1>:ud    r123.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     shl (1|M0)               r7.0<1>:d     r114.5<0;1,0>:d   5:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r104.0<1>:ud  r116.0<1;1,0>:ud  r5.7<0;1,0>:ud   {AccWrEn,Compacted,I@4}
        add (8|M0)               r8.1<2>:ud    r6.0<1;1,0>:ud    r122.0<1;1,0>:ud {Compacted,I@2}
        add (8|M0)               r103.0<1>:ud  acc0.0<1;1,0>:ud  r115.0<1;1,0>:ud
        addc (8|M0)              r101.0<1>:ud  r104.0<1;1,0>:ud  0x20:ud              {AccWrEn,Compacted,I@3}
        mov (8|M0)               r8.0<2>:d     r3.0<1;1,0>:d                   
        add (8|M0)               r100.0<1>:ud  acc0.0<1;1,0>:ud  r103.0<1;1,0>:ud {I@3}
        addc (8|M0)              r97.0<1>:ud   r121.0<1;1,0>:ud  r7.0<0;1,0>:ud   {AccWrEn,Compacted}
// Load scales 8h..8h+7 (two dwords per lane).
        send.ugm (8|M0)          r91      r8      null:0  0x0            0x04201580           {A@3,$4} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     shl (1|M0)               r117.0<1>:d   r114.5<0;1,0>:d   7:w               {Compacted}
(W)     mov (1|M0)               r95.2<1>:f    0.0:f                               {Compacted}
(W)     mov (1|M0)               r95.1<1>:f    0xF0F0F0F:f                              
(W)     mov (1|M0)               r114.7<1>:d   8:w                              
(W)     mov (1|M0)               r114.6<1>:d   16:w                              
(W)     mov (1|M0)               r95.0<1>:d    0:w                              
        add (8|M0)               r96.0<1>:ud   acc0.0<1;1,0>:ud  r120.0<1;1,0>:ud
// Loop over the octets o: values l = 8o..8o+7 of each of the four quarters of the half.
L1952:
(W)     shl (1|M0)               r2.0<1>:d     r95.0<0;1,0>:d    3:w               {Compacted,I@2}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r95.0<0;1,0>:ud   0x3:uw             
        addc (8|M0)              r3.0<1>:ud    r104.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     or (1|M0)                r2.1<1>:d     r117.0<0;1,0>:d   r2.0<0;1,0>:d    {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r101.0<1;1,0>:ud  r2.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r2.1<0;1,0>:d     2:w               {I@3}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r9.0<1>:ud    r97.0<1;1,0>:ud   r2.0<0;1,0>:ud   {AccWrEn,Compacted}
(W)     or (1|M0)                r2.2<1>:d     r2.1<0;1,0>:d     32:w              
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r11.0<1>:ud   r5.7<0;1,0>:ud    r114.4<0;1,0>:ud {AccWrEn,I@5}
(W)     shl (1|M0)               r2.3<1>:d     r2.2<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r12.0<1>:ud   r11.0<0;1,0>:ud   r114.2<0;1,0>:ud {AccWrEn,I@3}
        add (8|M0)               r56.1<2>:ud   r10.0<1;1,0>:ud   r96.0<1;1,0>:ud  {Compacted}
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r13.0<1>:ud   r11.0<0;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn}
        mov (8|M0)               r56.0<2>:d    r9.0<1;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r11.0<0;1,0>:ud   r113.6<0;1,0>:ud {AccWrEn}
// Load ql bytes 64h + 8o.. (two dwords per lane): low nibbles of quarter 0, high of quarter 2.
        send.ugm (8|M0)          r60      r56     null:0  0x0            0x04201580           {A@3,$5} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r19.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r17.0<1>:ud   r11.0<0;1,0>:ud   r113.4<0;1,0>:ud {AccWrEn}
        add (8|M0)               r62.1<2>:ud   r6.0<1;1,0>:ud    r103.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r20.0<1>:ud   r11.0<0;1,0>:ud   r113.2<0;1,0>:ud {AccWrEn}
        mov (8|M0)               r62.0<2>:d    r3.0<1;1,0>:d                   
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r21.0<1>:ud   r11.0<0;1,0>:ud   r113.0<0;1,0>:ud {AccWrEn}
// Load ql bytes 64h + 32 + 8o..: low nibbles of quarter 1, high of quarter 3.
        send.ugm (8|M0)          r66      r62     null:0  0x0            0x04201580           {A@3,$6} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r23.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r24.0<1>:ud   r11.0<0;1,0>:ud   r95.6<0;1,0>:ud  {AccWrEn}
        add (8|M0)               r64.1<2>:ud   r8.0<1;1,0>:ud    r100.0<1;1,0>:ud {Compacted}
(W)     mov (1|M0)               r26.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r25.0<1>:ud   r11.0<0;1,0>:ud   r95.4<0;1,0>:ud  {AccWrEn}
        mov (8|M0)               r64.0<2>:d    r7.0<1;1,0>:d                   
(W)     mov (1|M0)               r27.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r28.0<1>:ud   r2.3<0;1,0>:ud    r114.4<0;1,0>:ud {AccWrEn}
(W)     or (1|M0)                r2.3<1>:d     r2.1<0;1,0>:d     64:w              
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r28.0<0;1,0>:ud   r114.2<0;1,0>:ud {AccWrEn,I@3}
(W)     shl (1|M0)               r2.4<1>:d     r2.3<0;1,0>:d     2:w               {I@3}
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r28.0<0;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn}
// Load qh bytes 32h + 8o..: the two high bits of every quarter's value.
        send.ugm (8|M0)          r70      r64     null:0  0x0            0x04201580           {$7} // wr:2+0, rd:2; load.ugm.d32x2.a64
(W)     mov (1|M0)               r34.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r28.0<0;1,0>:ud   r113.6<0;1,0>:ud {AccWrEn}
(W)     shr (1|M0)               r5.7<1>:ud    r2.1<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r28.0<0;1,0>:ud   r113.4<0;1,0>:ud {AccWrEn}
(W)     shr (1|M0)               r12.2<1>:ud   r2.2<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r37.0<1>:ud   r28.0<0;1,0>:ud   r113.2<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r12.1<1>:ud   r14.0<0;0>:ud     r5.7<0;0>:ud      r114.3<0>:ud     {I@6}
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r39.0<1>:ud   r28.0<0;1,0>:ud   r113.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r11.2<2>:d    r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r42.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r40.0<1>:ud   r28.0<0;1,0>:ud   r95.6<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r9.0<2>:f     r13.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r43.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r41.0<1>:ud   r28.0<0;1,0>:ud   r95.4<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r6.0<2>:f     r16.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r46.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r44.0<1>:ud   r2.4<0;1,0>:ud    r114.4<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r3.0<2>:f     r17.0<0;1,0>:f                   {Compacted}
(W)     mov (1|M0)               r47.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r45.0<1>:ud   r44.0<0;1,0>:ud   r114.2<0;1,0>:ud {AccWrEn,I@2}
(W)     mov (1|M0)               r3.2<2>:d     r20.0<0;1,0>:d                  
(W)     mov (1|M0)               r50.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r48.0<1>:ud   r44.0<0;1,0>:ud   r114.0<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r3.4<2>:d     r21.0<0;1,0>:d                  
(W)     mov (1|M0)               r51.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r49.0<1>:ud   r44.0<0;1,0>:ud   r113.6<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r3.6<2>:d     r24.0<0;1,0>:d                  
(W)     mov (1|M0)               r6.2<2>:d     r25.0<0;1,0>:d                  
(W)     add3 (1|M0)              r5.7<1>:ud    r30.0<0;0>:ud     r12.2<0;0>:ud     r114.3<0>:ud    
(W)     add3 (1|M0)              r11.3<2>:ud   r15.0<0;0>:ud     r12.1<0;0>:ud     r114.1<0>:ud    
(W)     add3 (1|M0)              r9.1<2>:ud    r18.0<0;0>:ud     r12.1<0;0>:ud     r113.7<0>:ud    
(W)     add3 (1|M0)              r6.1<2>:ud    r19.0<0;0>:ud     r12.1<0;0>:ud     r113.5<0>:ud    
(W)     add3 (1|M0)              r3.1<2>:ud    r2.0<0;0>:ud      r12.1<0;0>:ud     r113.3<0>:ud    
(W)     add3 (1|M0)              r3.3<2>:ud    r22.0<0;0>:ud     r12.1<0;0>:ud     r113.1<0>:ud    
(W)     add3 (1|M0)              r3.5<2>:ud    r23.0<0;0>:ud     r12.1<0;0>:ud     r95.7<0>:ud     
(W)     add3 (1|M0)              r3.7<2>:ud    r26.0<0;0>:ud     r12.1<0;0>:ud     r95.5<0>:ud     
(W)     add3 (1|M0)              r6.3<2>:ud    r27.0<0;0>:ud     r12.1<0;0>:ud     r95.3<0>:ud     
(W)     mov (1|M0)               r54.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r52.0<1>:ud   r44.0<0;1,0>:ud   r113.4<0;1,0>:ud {AccWrEn}
(W)     shr (1|M0)               r8.0<1>:ud    r2.3<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r7.2<2>:d     r29.0<0;1,0>:d                  
(W)     mov (1|M0)               r7.4<2>:d     r32.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.2<2>:d     r33.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.6<2>:d     r37.0<0;1,0>:d                  
(W)     mov (1|M0)               r2.4<2>:d     r36.0<0;1,0>:d                  
(W)     add3 (1|M0)              r7.3<2>:ud    r31.0<0;0>:ud     r5.7<0;0>:ud      r114.1<0>:ud    
(W)     add3 (1|M0)              r7.5<2>:ud    r34.0<0;0>:ud     r5.7<0;0>:ud      r113.7<0>:ud    
(W)     add3 (1|M0)              r2.5<2>:ud    r11.0<0;0>:ud     r5.7<0;0>:ud      r113.3<0>:ud    
(W)     add3 (1|M0)              r2.7<2>:ud    r38.0<0;0>:ud     r5.7<0;0>:ud      r113.1<0>:ud    
(W)     mov (2|M0)               r7.0<1>:ud    r11.2<1;1,0>:ud                 
(W)     mov (2|M0)               r10.0<1>:f    r9.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r13.0<1>:f    r6.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r14.0<1>:f    r3.0<1;1,0>:f                    {Compacted,F@3}
(W)     mov (2|M0)               r15.0<1>:ud   r3.2<1;1,0>:ud                  
(W)     mov (2|M0)               r16.0<1>:ud   r3.4<1;1,0>:ud                  
(W)     mov (2|M0)               r17.0<1>:ud   r3.6<1;1,0>:ud                  
(W)     mov (2|M0)               r18.0<1>:ud   r6.2<1;1,0>:ud                  
(W)     mov (1|M0)               r55.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     add3 (1|M0)              r2.3<2>:ud    r35.0<0;0>:ud     r5.7<0;0>:ud      r113.5<0>:ud    
(W)     add3 (1|M0)              r3.1<2>:ud    r42.0<0;0>:ud     r5.7<0;0>:ud      r95.7<0>:ud      {F@1}
(W)     mov (1|M0)               r3.0<2>:f     r39.0<0;1,0>:f                   {Compacted}
(W)     add3 (1|M0)              r3.3<2>:ud    r43.0<0;0>:ud     r5.7<0;0>:ud      r95.5<0>:ud     
(W)     mov (1|M0)               r3.2<2>:d     r40.0<0;1,0>:d                  
(W)     add3 (1|M0)              r3.5<2>:ud    r46.0<0;0>:ud     r5.7<0;0>:ud      r95.3<0>:ud     
(W)     mov (1|M0)               r3.4<2>:d     r41.0<0;1,0>:d                  
(W)     addc (1|M0)              r28.0<1>:ud   r44.0<0;1,0>:ud   r113.2<0;1,0>:ud {AccWrEn}
// Load eight activations of one token (128h + 32q + 8o..) into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r12      r7      null:0  0x0            0x0210C580           {$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r20      r10     null:0  0x0            0x0210C580           {$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r21      r13     null:0  0x0            0x0210C580           {$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r24      r14     null:0  0x0            0x0210C580           {$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r25      r15     null:0  0x0            0x0210C580           {$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r29      r16     null:0  0x0            0x0210C580           {A@7,$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r32      r17     null:0  0x0            0x0210C580           {A@7,$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r33      r18     null:0  0x0            0x0210C580           {A@7,$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (2|M0)               r11.0<1>:ud   r7.4<1;1,0>:ud                  
(W)     mov (2|M0)               r22.0<1>:ud   r2.6<1;1,0>:ud                  
(W)     add3 (1|M0)              r9.0<1>:ud    r47.0<0;0>:ud     r8.0<0;0>:ud      r114.3<0>:ud    
(W)     mov (2|M0)               r6.0<1>:ud    r7.2<1;1,0>:ud                  
(W)     mov (2|M0)               r19.0<1>:ud   r2.2<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r23.0<1>:f    r3.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (1|M0)               r58.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$9.src}
(W)     mov (2|M0)               r10.0<1>:ud   r3.2<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (2|M0)               r13.0<1>:ud   r3.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r8.0<1>:ud    r2.4<1;1,0>:ud                  
        sync.nop                             null                             {Compacted,$14.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r17      r11     null:0  0x0            0x0210C580           {A@7,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r40      r22     null:0  0x0            0x0210C580           {A@7,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$13.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r16      r6      null:0  0x0            0x0210C580           {A@6,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r36      r19     null:0  0x0            0x0210C580           {A@5,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r41      r23     null:0  0x0            0x0210C580           {$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r37      r8      null:0  0x0            0x0210C580           {A@1,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r6.4<2>:d     r48.0<0;1,0>:d                   {$2.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r48      r13     null:0  0x0            0x0210C580           {A@1,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r6.6<2>:d     r49.0<0;1,0>:d                  
(W)     mov (1|M0)               r6.2<2>:d     r45.0<0;1,0>:d                  
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r45      r10     null:0  0x0            0x0210C580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r7.0<2>:f     r52.0<0;1,0>:f                   {Compacted,$8.src}
(W)     add3 (1|M0)              r6.3<2>:ud    r50.0<0;0>:ud     r9.0<0;0>:ud      r114.1<0>:ud    
(W)     add3 (1|M0)              r6.5<2>:ud    r51.0<0;0>:ud     r9.0<0;0>:ud      r113.7<0>:ud    
(W)     add3 (1|M0)              r6.7<2>:ud    r54.0<0;0>:ud     r9.0<0;0>:ud      r113.5<0>:ud    
(W)     add3 (1|M0)              r7.1<2>:ud    r55.0<0;0>:ud     r9.0<0;0>:ud      r113.3<0>:ud    
(W)     mov (1|M0)               r2.2<2>:d     r28.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.3<2>:ud    r58.0<0;0>:ud     r9.0<0;0>:ud      r113.1<0>:ud    
(W)     addc (1|M0)              r53.0<1>:ud   r44.0<0;1,0>:ud   r113.0<0;1,0>:ud {AccWrEn}
(W)     mov (2|M0)               r3.0<1>:ud    r6.2<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mov (2|M0)               r14.0<1>:ud   r6.4<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$12.src}
(W)     mov (2|M0)               r15.0<1>:ud   r6.6<1;1,0>:ud                   {I@7}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (2|M0)               r18.0<1>:f    r7.0<1;1,0>:f                    {Compacted,A@1}
(W)     mov (2|M0)               r26.0<1>:ud   r2.2<1;1,0>:ud                   {I@5}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r28      r3      null:0  0x0            0x0210C580           {A@4,$8} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r49      r14     null:0  0x0            0x0210C580           {A@3,$9} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r52      r15     null:0  0x0            0x0210C580           {A@2,$10} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,F@1}
        sync.nop                             null                             {Compacted,$5.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r8       r18     null:0  0x0            0x0210C580           {$11} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (1|M0)               r2.4<2>:d     r53.0<0;1,0>:d                  
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r53      r26     null:0  0x0            0x0210C580           {A@1,$12} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Per quarter: the 6-bit values (nibble | high bits << 4) - 32 as floats, then per token part = sum over j of
// w[j] * activation j (a scalar region of the loaded register) and sum = fma(part, d * scale, sum).
        shl (8|M0)               r56.0<1>:d    r60.0<1;1,0>:d    4:w               {Compacted,$5.dst}
        shl (8|M0)               r13.0<1>:d    r60.0<1;1,0>:d    2:w               {Compacted,$6.src}
        and (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    808464432:d               {I@2}
        and (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    808464432:d               {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r66.0<1;0>:ud     r95.1<0;0>:ud     r56.0<1>:ud      {I@2} // s0&s1|s2
        sync.nop                             null                             {Compacted,$7.dst}
        bfn.0xF8 (8|M0)          r13.0<1>:ud   r70.0<1;0>:ud     r95.1<0;0>:ud     r13.0<1>:ud      {I@2} // s0&s1|s2
        add (8|M0)               r6.0<1>:d     r56.0<1;1,0>:d    1616928864:d               {I@2}
        and (8|M0)               r57.0<1>:d    r60.0<1;1,0>:d    808464432:d              
        shl (8|M0)               r64.0<1>:d    r61.0<1;1,0>:d    4:w               {Compacted}
        shr (8|M0)               acc2.0<1>:ud  r66.0<1;1,0>:ud   4:w              
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r14.0<1>:d    r13.0<1;1,0>:d    1616928864:d               {I@5}
        sync.nop                             null                             {Compacted,$8.src}
        xor (8|M0)               r3.0<2>:b     r6.0<4;1,0>:b     -128:w               {I@5}
        shl (8|M0)               r65.0<1>:d    r61.0<1;1,0>:d    2:w               {Compacted}
        xor (8|M0)               r11.0<2>:b    r6.1<4;1,0>:b     -128:w               {$0.src}
        and (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    808464432:d               {I@6}
        bfn.0xF8 (8|M0)          r57.0<1>:ud   acc2.0<1;0>:ud    r95.1<0;0>:ud     r57.0<1>:ud      // s0&s1|s2
        sync.nop                             null                             {Compacted,$3.src}
        xor (8|M0)               r19.0<2>:b    r14.0<4;1,0>:b    -128:w               {I@6}
        sync.nop                             null                             {Compacted,$11.src}
        mov (8|M0)               r18.0<4>:ub   r3.0<2;1,0>:ub                   {I@6}
        xor (8|M0)               r26.0<2>:b    r6.2<4;1,0>:b     -128:w               {$12.src}
        and (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    808464432:d               {I@7}
        mov (8|M0)               r27.0<4>:ub   r11.0<2;1,0>:ub                  {I@7}
        bfn.0xF8 (8|M0)          r64.0<1>:ud   r67.0<1;0>:ud     r95.1<0;0>:ud     r64.0<1>:ud      {I@7} // s0&s1|s2
        xor (8|M0)               r10.0<2>:b    r14.1<4;1,0>:b    -128:w              
        sync.nop                             null                             {Compacted,$1.src}
        add (8|M0)               r22.0<1>:d    r57.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r13.0<4>:ub   r19.0<2;1,0>:ub                  {I@7}
        mov (8|M0)               r38.0<1>:f    r18.0<4;1,0>:b                   {I@7}
(W)     mov (1|M0)               r59.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        xor (8|M0)               r3.0<2>:b     r6.3<4;1,0>:b     -128:w              
        mov (8|M0)               r34.0<4>:ub   r26.0<2;1,0>:ub                  {I@7}
        bfn.0xF8 (8|M0)          r65.0<1>:ud   r71.0<1;0>:ud     r95.1<0;0>:ud     r65.0<1>:ud      {I@7} // s0&s1|s2
        xor (8|M0)               r11.0<2>:b    r14.2<4;1,0>:b    -128:w              
        mov (8|M0)               r39.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        add (8|M0)               r64.0<1>:d    r64.0<1;1,0>:d    1616928864:d               {I@7}
        xor (8|M0)               r30.0<2>:b    r22.0<4;1,0>:b    -128:w               {I@7}
        mov (8|M0)               r55.0<1>:f    r13.0<4;1,0>:b                   {I@7}
        sync.nop                             null                             {Compacted,$8.dst}
        mad (8|M0)               acc0.0<1>:f   r95.2<0;0>:f      r38.0<1;0>:f      r12.0<0>:f       {Compacted,A@3}
        mad (8|M0)               acc1.0<1>:f   r95.2<0;0>:f      r38.0<1;0>:f      r20.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc2.0<1>:f   r95.2<0;0>:f      r38.0<1;0>:f      r21.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               acc3.0<1>:f   r95.2<0;0>:f      r38.0<1;0>:f      r24.0<0>:f       {Compacted,$11.dst}
        mad (8|M0)               r50.0<1>:f    r95.2<0;0>:f      r38.0<1;0>:f      r25.0<0>:f       {Compacted,$12.dst}
        mad (8|M0)               r51.0<1>:f    r95.2<0;0>:f      r38.0<1;0>:f      r29.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               r19.0<1>:f    r95.2<0;0>:f      r38.0<1;0>:f      r32.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               r54.0<1>:f    r95.2<0;0>:f      r38.0<1;0>:f      r33.0<0>:f       {Compacted,$15.dst}
        mov (8|M0)               r27.0<4>:ub   r10.0<2;1,0>:ub                  {F@7}
        and (8|M0)               r56.0<1>:d    r61.0<1;1,0>:d    808464432:d              
        xor (8|M0)               r35.0<2>:b    r22.1<4;1,0>:b    -128:w              
(W)     add3 (1|M0)              r2.5<2>:ud    r59.0<0;0>:ud     r9.0<0;0>:ud      r95.7<0>:ud     
        shr (8|M0)               r26.0<1>:ud   r67.0<1;1,0>:ud   4:w              
        mov (8|M0)               r58.0<4>:ub   r3.0<2;1,0>:ub                   {I@7}
        add (8|M0)               r65.0<1>:d    r65.0<1;1,0>:d    1616928864:d               {I@7}
        mov (8|M0)               r7.0<1>:d     r64.0<1;1,0>:d                   {I@7}
        xor (8|M0)               r43.0<2>:b    r64.0<4;1,0>:b    -128:w              
        mov (8|M0)               r42.0<4>:ub   r30.0<2;1,0>:ub                  {I@7}
        mad (8|M0)               r57.0<1>:f    acc0.0<1;0>:f     r39.0<1;0>:f      r12.1<0>:f       {Compacted}
        mov (8|M0)               r38.0<1>:f    r34.0<4;1,0>:b                  
        mov (8|M0)               r86.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r3.0<4>:ub    r11.0<2;1,0>:ub                 
        xor (8|M0)               r64.0<2>:b    r14.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r39.0<1;0>:f      r20.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r39.0<1;0>:f      r21.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r39.0<1;0>:f      r24.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r50.0<1;0>:f      r39.0<1;0>:f      r25.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r63.0<1>:f    r51.0<1;0>:f      r39.0<1;0>:f      r29.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r66.0<1>:f    r19.0<1;0>:f      r39.0<1;0>:f      r32.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r30.0<1>:f    r54.0<1;0>:f      r39.0<1;0>:f      r33.1<0>:f       {Compacted,A@3}
        mad (8|M0)               r31.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r16.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               r34.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r17.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               r18.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r36.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               r46.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r37.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r47.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r40.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               r50.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r41.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r67.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r45.0<0>:f       {Compacted}
        mad (8|M0)               r39.0<1>:f    r95.2<0;0>:f      r55.0<1;0>:f      r48.0<0>:f       {Compacted}
        bfn.0xF8 (8|M0)          r56.0<1>:ud   r26.0<1;0>:ud     r95.1<0;0>:ud     r56.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r74.0<1>:f    r58.0<4;1,0>:b                  
        mov (8|M0)               r15.0<1>:d    r65.0<1;1,0>:d                   {$10.src}
        mov (8|M0)               r78.0<1>:f    r42.0<4;1,0>:b                  
        mov (8|M0)               r27.0<4>:ub   r35.0<2;1,0>:ub                 
        xor (8|M0)               r11.0<2>:b    r7.1<4;1,0>:b     -128:w              
        xor (8|M0)               r19.0<2>:b    r22.2<4;1,0>:b    -128:w              
        mad (8|M0)               r51.0<1>:f    r57.0<1;0>:f      r38.0<1;0>:f      r12.2<0>:f       {Compacted}
        mov (8|M0)               r54.0<4>:ub   r43.0<2;1,0>:ub                 
        mad (8|M0)               r68.0<1>:f    acc1.0<1;0>:f     r38.0<1;0>:f      r20.2<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    acc2.0<1;0>:f     r38.0<1;0>:f      r21.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     r38.0<1;0>:f      r24.2<0>:f       {Compacted}
        mad (8|M0)               r55.0<1>:f    acc0.0<1;0>:f     r38.0<1;0>:f      r25.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r63.0<1;0>:f      r38.0<1;0>:f      r29.2<0>:f       {Compacted,I@6}
        mad (8|M0)               r77.0<1>:f    r66.0<1;0>:f      r38.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r30.0<1;0>:f      r38.0<1;0>:f      r33.2<0>:f       {Compacted}
        mov (8|M0)               r58.0<1>:f    r3.0<4;1,0>:b                   
        mad (8|M0)               acc1.0<1>:f   r31.0<1;0>:f      r86.0<1;0>:f      r16.1<0>:f       {Compacted}
        xor (8|M0)               r35.0<2>:b    r65.0<4;1,0>:b    -128:w              
        mov (8|M0)               r43.0<4>:ub   r64.0<2;1,0>:ub                 
        mad (8|M0)               r72.0<1>:f    r34.0<1;0>:f      r86.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r18.0<1;0>:f      r86.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r46.0<1;0>:f      r86.0<1;0>:f      r37.1<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r47.0<1;0>:f      r86.0<1;0>:f      r40.1<0>:f       {Compacted}
        mad (8|M0)               r63.0<1>:f    r50.0<1;0>:f      r86.0<1;0>:f      r41.1<0>:f       {Compacted}
        mad (8|M0)               r66.0<1>:f    r67.0<1;0>:f      r86.0<1;0>:f      r45.1<0>:f       {Compacted}
        mad (8|M0)               r30.0<1>:f    r39.0<1;0>:f      r86.0<1;0>:f      r48.1<0>:f       {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r95.0<0;1,0>:d    2:w               {Compacted}
        add (8|M0)               r56.0<1>:d    r56.0<1;1,0>:d    1616928864:d              
        mov (8|M0)               r90.0<1>:f    r27.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r57.0<4>:ub   r11.0<2;1,0>:ub                  {I@7}
        xor (8|M0)               r38.0<2>:b    r22.3<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r82.0<1>:f    r54.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r3.0<4>:ub    r19.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               acc2.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r28.0<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r16.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r49.0<0>:f       {Compacted,$9.dst}
        mad (8|M0)               acc0.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r52.0<0>:f       {Compacted,$10.dst}
        mad (8|M0)               r46.0<1>:f    r95.2<0;0>:f      r78.0<1;0>:f      r8.0<0>:f        {Compacted,$11.dst}
        mad (8|M0)               r47.0<1>:f    r95.2<0;0>:f      r78.0<1;0>:f      r53.0<0>:f       {Compacted,$12.dst}
        xor (8|M0)               r50.0<2>:b    r7.2<4;1,0>:b     -128:w               {F@7}
        mad (8|M0)               r39.0<1>:f    r51.0<1;0>:f      r74.0<1;0>:f      r12.3<0>:f       {Compacted}
        mov (8|M0)               r86.0<1>:f    r43.0<4;1,0>:b                   {I@7}
        mad (8|M0)               r59.0<1>:f    r68.0<1;0>:f      r74.0<1;0>:f      r20.3<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r69.0<1;0>:f      r74.0<1;0>:f      r21.3<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r76.0<1;0>:f      r74.0<1;0>:f      r24.3<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r55.0<1;0>:f      r74.0<1;0>:f      r25.3<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r26.0<1;0>:f      r74.0<1;0>:f      r29.3<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r77.0<1;0>:f      r74.0<1;0>:f      r32.3<0>:f       {Compacted}
        mad (8|M0)               r75.0<1>:f    r79.0<1;0>:f      r74.0<1;0>:f      r33.3<0>:f       {Compacted}
        xor (8|M0)               r19.0<2>:b    r15.1<4;1,0>:b    -128:w              
        mov (8|M0)               r51.0<4>:ub   r35.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r11.0<1>:f    r72.0<1;0>:f      r58.0<1;0>:f      r17.2<0>:f       {Compacted,I@6}
        mad (8|M0)               r68.0<1>:f    r13.0<1;0>:f      r58.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r10.0<1;0>:f      r58.0<1;0>:f      r37.2<0>:f       {Compacted}
        mad (8|M0)               r76.0<1>:f    r62.0<1;0>:f      r58.0<1;0>:f      r40.2<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    r63.0<1;0>:f      r58.0<1;0>:f      r41.2<0>:f       {Compacted}
        mad (8|M0)               r26.0<1>:f    r66.0<1;0>:f      r58.0<1;0>:f      r45.2<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    r30.0<1;0>:f      r58.0<1;0>:f      r48.2<0>:f       {Compacted}
(W)     and (1|M0)               r2.0<1>:d     r5.7<0;1,0>:d     8:w               {Compacted}
        mov (8|M0)               r23.0<1>:d    r56.0<1;1,0>:d                  
        xor (8|M0)               r54.0<2>:b    r56.0<4;1,0>:b    -128:w              
        mov (8|M0)               r98.0<1>:f    r3.0<4;1,0>:b                    {I@7}
        mad (8|M0)               r42.0<1>:f    acc2.0<1;0>:f     r90.0<1;0>:f      r28.1<0>:f       {Compacted}
        mov (8|M0)               r74.0<1>:f    r57.0<4;1,0>:b                  
        mad (8|M0)               r6.0<1>:f     acc1.0<1;0>:f     r86.0<1;0>:f      r16.3<0>:f       {Compacted}
        mov (8|M0)               r35.0<4>:ub   r38.0<2;1,0>:ub                 
        mad (8|M0)               r43.0<1>:f    acc3.0<1;0>:f     r90.0<1;0>:f      r49.1<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    acc0.0<1;0>:f     r90.0<1;0>:f      r52.1<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r46.0<1;0>:f      r90.0<1;0>:f      r8.1<0>:f        {Compacted}
        mad (8|M0)               r55.0<1>:f    r47.0<1;0>:f      r90.0<1;0>:f      r53.1<0>:f       {Compacted}
        xor (8|M0)               r62.0<2>:b    r7.3<4;1,0>:b     -128:w              
        mad (8|M0)               acc2.0<1>:f   r39.0<1;0>:f      r82.0<1;0>:f      r12.4<0>:f       {Compacted}
        xor (8|M0)               r58.0<2>:b    r15.2<4;1,0>:b    -128:w               {F@7}
        mov (8|M0)               r63.0<1>:f    r51.0<4;1,0>:b                   {I@7}
        mov (8|M0)               r56.0<4>:ub   r50.0<2;1,0>:ub                 
        mad (8|M0)               r31.0<1>:f    r59.0<1;0>:f      r82.0<1;0>:f      r20.4<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r27.0<1;0>:f      r82.0<1;0>:f      r21.4<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r64.0<1;0>:f      r82.0<1;0>:f      r24.4<0>:f       {Compacted,I@4}
        mad (8|M0)               r34.0<1>:f    r65.0<1;0>:f      r82.0<1;0>:f      r25.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r67.0<1;0>:f      r82.0<1;0>:f      r29.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r73.0<1;0>:f      r82.0<1;0>:f      r32.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r75.0<1;0>:f      r82.0<1;0>:f      r33.4<0>:f       {Compacted}
        mov (8|M0)               r7.0<4>:ub    r19.0<2;1,0>:ub                 
        mad (8|M0)               r39.0<1>:f    r11.0<1;0>:f      r86.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r68.0<1;0>:f      r86.0<1;0>:f      r36.3<0>:f       {Compacted,I@2}
        mad (8|M0)               r57.0<1>:f    r69.0<1;0>:f      r86.0<1;0>:f      r37.3<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r76.0<1;0>:f      r86.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r79.0<1>:f    r81.0<1;0>:f      r86.0<1;0>:f      r41.3<0>:f       {Compacted}
        mad (8|M0)               r83.0<1>:f    r26.0<1;0>:f      r86.0<1;0>:f      r45.3<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r77.0<1;0>:f      r86.0<1;0>:f      r48.3<0>:f       {Compacted}
(W)     bfn.0xF8 (1|M0)          r2.2<1>:ud    r5.7<0;0>:ud      r114.7<0;0>:ud    r114.6<0>:ud     // s0&s1|s2
        mov (8|M0)               r66.0<1>:f    r35.0<4;1,0>:b                  
        mov (8|M0)               r51.0<4>:ub   r54.0<2;1,0>:ub                 
        xor (8|M0)               r27.0<2>:b    r23.1<4;1,0>:b    -128:w              
        mad (8|M0)               r59.0<1>:f    r42.0<1;0>:f      r98.0<1;0>:f      r28.2<0>:f       {Compacted}
        shr (8|M0)               r64.0<1>:ud   r91.0<1;1,0>:ud   r2.0<0;1,0>:d    {$4.dst}
        mad (8|M0)               r65.0<1>:f    acc2.0<1;0>:f     r74.0<1;0>:f      r12.5<0>:f       {Compacted}
        mov (8|M0)               r82.0<1>:f    r56.0<4;1,0>:b                  
        mad (8|M0)               r19.0<1>:f    r43.0<1;0>:f      r98.0<1;0>:f      r49.2<0>:f       {Compacted,I@5}
        mad (8|M0)               r11.0<1>:f    r13.0<1;0>:f      r98.0<1;0>:f      r52.2<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r10.0<1;0>:f      r98.0<1;0>:f      r8.2<0>:f        {Compacted}
        mad (8|M0)               r69.0<1>:f    r55.0<1;0>:f      r98.0<1;0>:f      r53.2<0>:f       {Compacted}
        mov (8|M0)               r26.0<4>:ub   r62.0<2;1,0>:ub                  {F@7}
        mov (8|M0)               r86.0<1>:f    r7.0<4;1,0>:b                   
        mad (8|M0)               r30.0<1>:f    r6.0<1;0>:f       r63.0<1;0>:f      r16.4<0>:f       {Compacted}
        mov (8|M0)               r56.0<4>:ub   r58.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r67.0<1>:f    r31.0<1;0>:f      r74.0<1;0>:f      r20.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r3.0<1;0>:f       r74.0<1;0>:f      r21.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r38.0<1;0>:f      r74.0<1;0>:f      r24.5<0>:f       {Compacted}
        mad (8|M0)               r54.0<1>:f    r34.0<1;0>:f      r74.0<1;0>:f      r25.5<0>:f       {Compacted,I@5}
        mad (8|M0)               r43.0<1>:f    r18.0<1;0>:f      r74.0<1;0>:f      r29.5<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r46.0<1;0>:f      r74.0<1;0>:f      r32.5<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r47.0<1;0>:f      r74.0<1;0>:f      r33.5<0>:f       {Compacted}
        xor (8|M0)               r55.0<2>:b    r15.3<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r31.0<1>:f    r39.0<1;0>:f      r63.0<1;0>:f      r17.4<0>:f       {Compacted}
        mad (8|M0)               r3.0<1>:f     r50.0<1;0>:f      r63.0<1;0>:f      r36.4<0>:f       {Compacted}
        mad (8|M0)               r38.0<1>:f    r57.0<1;0>:f      r63.0<1;0>:f      r37.4<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r72.0<1;0>:f      r63.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r79.0<1;0>:f      r63.0<1;0>:f      r41.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r83.0<1;0>:f      r63.0<1;0>:f      r45.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r73.0<1;0>:f      r63.0<1;0>:f      r48.4<0>:f       {Compacted}
        xor (8|M0)               r14.0<2>:b    r23.2<4;1,0>:b    -128:w              
        mov (8|M0)               r7.0<4>:ub    r27.0<2;1,0>:ub                  {I@6}
        mov (8|M0)               r102.0<1>:f   r26.0<4;1,0>:b                   {I@5}
        mov (8|M0)               r6.0<1>:f     r51.0<4;1,0>:b                  
        mov (8|M0)               r87.0<1>:f    r56.0<4;1,0>:b                   {I@4}
        mad (8|M0)               r15.0<1>:f    r59.0<1;0>:f      r66.0<1;0>:f      r28.3<0>:f       {Compacted,I@3}
        mad (8|M0)               r58.0<1>:f    r19.0<1;0>:f      r66.0<1;0>:f      r49.3<0>:f       {Compacted}
        mad (8|M0)               r62.0<1>:f    r11.0<1;0>:f      r66.0<1;0>:f      r52.3<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r68.0<1;0>:f      r66.0<1;0>:f      r8.3<0>:f        {Compacted}
        mad (8|M0)               r57.0<1>:f    r69.0<1;0>:f      r66.0<1;0>:f      r53.3<0>:f       {Compacted}
        mov (8|M0)               r39.0<1>:f    r64.0<4;1,0>:b                  
        mad (8|M0)               acc3.0<1>:f   r65.0<1;0>:f      r82.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r67.0<1;0>:f      r82.0<1;0>:f      r20.6<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r42.0<1;0>:f      r82.0<1;0>:f      r21.6<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r35.0<1;0>:f      r82.0<1;0>:f      r24.6<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r54.0<1;0>:f      r82.0<1;0>:f      r25.6<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r43.0<1;0>:f      r82.0<1;0>:f      r29.6<0>:f       {Compacted,I@1}
        mad (8|M0)               r19.0<1>:f    r13.0<1;0>:f      r82.0<1;0>:f      r32.6<0>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r10.0<1;0>:f      r82.0<1;0>:f      r33.6<0>:f       {Compacted}
        shr (8|M0)               r68.0<1>:ud   r91.0<1;1,0>:ud   r2.2<0;1,0>:d    {F@7}
        mad (8|M0)               r69.0<1>:f    r30.0<1;0>:f      r86.0<1;0>:f      r16.5<0>:f       {Compacted}
        mov (8|M0)               r64.0<4>:ub   r55.0<2;1,0>:ub                  {F@7}
        mad (8|M0)               r65.0<1>:f    r31.0<1;0>:f      r86.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               r67.0<1>:f    r3.0<1;0>:f       r86.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r38.0<1;0>:f      r86.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    r34.0<1;0>:f      r86.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r74.0<1>:f    r18.0<1;0>:f      r86.0<1;0>:f      r41.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r46.0<1;0>:f      r86.0<1;0>:f      r45.5<0>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r47.0<1;0>:f      r86.0<1;0>:f      r48.5<0>:f       {Compacted}
        mov (8|M0)               r99.0<1>:f    r7.0<4;1,0>:b                   
        mad (8|M0)               r26.0<1>:f    r15.0<1;0>:f      r6.0<1;0>:f       r28.4<0>:f       {Compacted}
        xor (8|M0)               r10.0<2>:b    r23.3<4;1,0>:b    -128:w               {F@7}
        mad (8|M0)               r76.0<1>:f    acc3.0<1;0>:f     r102.0<1;0>:f     r12.7<0>:f       {Compacted}
        mad (8|M0)               r77.0<1>:f    acc0.0<1;0>:f     r102.0<1;0>:f     r20.7<0>:f       {Compacted}
        mad (8|M0)               r80.0<1>:f    acc1.0<1;0>:f     r102.0<1;0>:f     r21.7<0>:f       {Compacted}
        mad (8|M0)               r81.0<1>:f    acc2.0<1;0>:f     r102.0<1;0>:f     r24.7<0>:f       {Compacted}
        mad (8|M0)               r84.0<1>:f    r51.0<1;0>:f      r102.0<1;0>:f     r25.7<0>:f       {Compacted}
        mad (8|M0)               r85.0<1>:f    r27.0<1;0>:f      r102.0<1;0>:f     r29.7<0>:f       {Compacted}
        mad (8|M0)               r88.0<1>:f    r19.0<1;0>:f      r102.0<1;0>:f     r32.7<0>:f       {Compacted}
        mad (8|M0)               r89.0<1>:f    r11.0<1;0>:f      r102.0<1;0>:f     r33.7<0>:f       {Compacted}
        mov (8|M0)               r30.0<4>:ub   r14.0<2;1,0>:ub                 
        mad (8|M0)               acc3.0<1>:f   r58.0<1;0>:f      r6.0<1;0>:f       r49.4<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r62.0<1;0>:f      r6.0<1;0>:f       r52.4<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   r50.0<1;0>:f      r6.0<1;0>:f       r8.4<0>:f        {Compacted}
        mad (8|M0)               acc2.0<1>:f   r57.0<1;0>:f      r6.0<1;0>:f       r53.4<0>:f       {Compacted}
        mul (8|M0)               r3.0<1>:f     r94.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        mov (8|M0)               r22.0<1>:f    r64.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r7.0<1>:f     r68.0<4;1,0>:b                  
        mad (8|M0)               r15.0<1>:f    r65.0<1;0>:f      r87.0<1;0>:f      r17.6<0>:f       {Compacted}
        mad (8|M0)               r12.0<1>:f    r67.0<1;0>:f      r87.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r42.0<1;0>:f      r87.0<1;0>:f      r37.6<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r35.0<1;0>:f      r87.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r74.0<1;0>:f      r87.0<1;0>:f      r41.6<0>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r43.0<1;0>:f      r87.0<1;0>:f      r45.6<0>:f       {Compacted}
        mad (8|M0)               r27.0<1>:f    r13.0<1;0>:f      r87.0<1;0>:f      r48.6<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r69.0<1;0>:f      r87.0<1;0>:f      r16.6<0>:f       {Compacted,I@1}
(W)     or (1|M0)                r5.7<1>:d     r2.1<0;1,0>:d     96:w              
        shr (8|M0)               r19.0<1>:ud   r92.0<1;1,0>:ud   r2.0<0;1,0>:d   
        mad (8|M0)               r11.0<1>:f    r26.0<1;0>:f      r99.0<1;0>:f      r28.5<0>:f       {Compacted}
        mov (8|M0)               r20.0<4>:ub   r10.0<2;1,0>:ub                 
        mov (8|M0)               r34.0<1>:f    r30.0<4;1,0>:b                  
        mad (8|M0)               r21.0<1>:f    acc3.0<1;0>:f     r99.0<1;0>:f      r49.5<0>:f       {Compacted}
        mad (8|M0)               r23.0<1>:f    acc0.0<1;0>:f     r99.0<1;0>:f      r52.5<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    acc1.0<1;0>:f     r99.0<1;0>:f      r8.5<0>:f        {Compacted}
        mad (8|M0)               r38.0<1>:f    acc2.0<1;0>:f     r99.0<1;0>:f      r53.5<0>:f       {Compacted}
        mul (8|M0)               r50.0<1>:f    r94.0<1;1,0>:f    r7.0<1;1,0>:f    {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r44.0<0;1,0>:ud   r95.6<0;1,0>:ud  {AccWrEn,A@3}
        mad (8|M0)               r32.0<1>:f    r105.0<1;0>:f     r76.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r33.0<1>:f    r106.0<1;0>:f     r77.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r35.0<1>:f    r107.0<1;0>:f     r80.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r13.0<1>:f    r108.0<1;0>:f     r81.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r39.0<1>:f    r109.0<1;0>:f     r84.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r26.0<1>:f    r110.0<1;0>:f     r85.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r30.0<1>:f    r111.0<1;0>:f     r88.0<1;0>:f      r3.0<1>:f        {Compacted}
        mad (8|M0)               r10.0<1>:f    r112.0<1;0>:f     r89.0<1;0>:f      r3.0<1>:f        {Compacted,I@2}
        mad (8|M0)               acc3.0<1>:f   r14.0<1;0>:f      r22.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r15.0<1;0>:f      r22.0<1;0>:f      r17.7<0>:f       {Compacted}
        mad (8|M0)               r64.0<1>:f    r12.0<1;0>:f      r22.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               r65.0<1>:f    r18.0<1;0>:f      r22.0<1;0>:f      r37.7<0>:f       {Compacted}
        mad (8|M0)               r68.0<1>:f    r31.0<1;0>:f      r22.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r69.0<1>:f    r24.0<1;0>:f      r22.0<1;0>:f      r41.7<0>:f       {Compacted}
        mad (8|M0)               r72.0<1>:f    r25.0<1;0>:f      r22.0<1;0>:f      r45.7<0>:f       {Compacted}
        mad (8|M0)               r73.0<1>:f    r27.0<1;0>:f      r22.0<1;0>:f      r48.7<0>:f       {Compacted}
(W)     shl (1|M0)               r9.1<1>:d     r5.7<0;1,0>:d     2:w              
        mov (8|M0)               r42.0<1>:f    r19.0<4;1,0>:b                  
        mad (8|M0)               r43.0<1>:f    r11.0<1;0>:f      r34.0<1;0>:f      r28.6<0>:f       {Compacted}
        mov (8|M0)               r3.0<1>:f     r20.0<4;1,0>:b                  
        mad (8|M0)               r46.0<1>:f    r21.0<1;0>:f      r34.0<1;0>:f      r49.6<0>:f       {Compacted}
        mad (8|M0)               r14.0<1>:f    r23.0<1;0>:f      r34.0<1;0>:f      r52.6<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r29.0<1;0>:f      r34.0<1;0>:f      r8.6<0>:f        {Compacted}
        mad (8|M0)               r12.0<1>:f    r38.0<1;0>:f      r34.0<1;0>:f      r53.6<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r32.0<1;0>:f      acc3.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r16.0<1>:f    r33.0<1;0>:f      acc2.0<1;0>:f     r50.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r35.0<1;0>:f      r64.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r13.0<1;0>:f      r65.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r22.0<1>:f    r39.0<1;0>:f      r68.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r19.0<1>:f    r26.0<1;0>:f      r69.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r11.0<1>:f    r30.0<1;0>:f      r72.0<1;0>:f      r50.0<1>:f       {Compacted}
        mad (8|M0)               r20.0<1>:f    r10.0<1;0>:f      r73.0<1;0>:f      r50.0<1>:f       {Compacted}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r28.0<1>:ud   r44.0<0;1,0>:ud   r95.4<0;1,0>:ud  {AccWrEn}
        mul (8|M0)               r27.0<1>:f    r94.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   r43.0<1;0>:f      r3.0<1;0>:f       r28.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r46.0<1;0>:f      r3.0<1;0>:f       r49.7<0>:f       {Compacted}
        mad (8|M0)               r37.0<1>:f    r14.0<1;0>:f      r3.0<1;0>:f       r52.7<0>:f       {Compacted}
        mad (8|M0)               r32.0<1>:f    r15.0<1;0>:f      r3.0<1;0>:f       r8.7<0>:f        {Compacted}
        mad (8|M0)               r33.0<1>:f    r12.0<1;0>:f      r3.0<1;0>:f       r53.7<0>:f       {Compacted}
(W)     mov (1|M0)               r14.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@3}
(W)     addc (1|M0)              r8.0<1>:ud    r9.1<0;1,0>:ud    r114.4<0;1,0>:ud {AccWrEn,I@4}
        mad (8|M0)               r23.0<1>:f    r7.0<1;0>:f       acc3.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r13.0<1>:f    r16.0<1;0>:f      acc2.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r24.0<1>:f    r17.0<1;0>:f      r37.0<1;0>:f      r27.0<1>:f       {Compacted}
        mad (8|M0)               r25.0<1>:f    r18.0<1;0>:f      r32.0<1;0>:f      r27.0<1>:f       {Compacted,F@5}
        mad (8|M0)               r26.0<1>:f    r22.0<1;0>:f      r33.0<1;0>:f      r27.0<1>:f       {Compacted,F@5}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,F@5}
(W)     addc (1|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r114.2<0;1,0>:ud {AccWrEn,I@2}
(W)     shr (1|M0)               r8.1<1>:ud    r5.7<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r15.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r16.0<1>:ud   r8.0<0;1,0>:ud    r114.0<0;1,0>:ud {AccWrEn,F@4}
(W)     mov (1|M0)               r2.6<2>:d     r2.0<0;1,0>:d                   
(W)     mov (1|M0)               r18.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@2}
(W)     addc (1|M0)              r17.0<1>:ud   r8.0<0;1,0>:ud    r113.6<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r2.7<2>:ud    r10.0<0;0>:ud     r9.0<0;0>:ud      r95.5<0>:ud     
(W)     mov (1|M0)               r22.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted,F@1}
(W)     addc (1|M0)              r21.0<1>:ud   r8.0<0;1,0>:ud    r113.4<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r7.3<2>:ud    r14.0<0;0>:ud     r9.0<0;0>:ud      r95.3<0>:ud     
(W)     mov (1|M0)               r30.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r29.0<1>:ud   r8.0<0;1,0>:ud    r113.2<0;1,0>:ud {AccWrEn}
(W)     mov (1|M0)               r7.2<2>:d     r28.0<0;1,0>:d                  
(W)     mov (1|M0)               r31.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r32.0<1>:ud   r8.0<0;1,0>:ud    r113.0<0;1,0>:ud {AccWrEn}
(W)     add3 (1|M0)              r12.1<1>:ud   r7.0<0;0>:ud      r8.1<0;0>:ud      r114.3<0>:ud    
(W)     mov (1|M0)               r35.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r33.0<1>:ud   r8.0<0;1,0>:ud    r95.6<0;1,0>:ud  {AccWrEn}
(W)     mov (2|M0)               r37.0<1>:ud   r2.4<1;1,0>:ud                  
(W)     mov (1|M0)               r38.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r36.0<1>:ud   r8.0<0;1,0>:ud    r95.4<0;1,0>:ud  {AccWrEn}
(W)     mov (1|M0)               r12.2<2>:d    r12.0<0;1,0>:d                  
(W)     mov (1|M0)               r39.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r16.2<2>:d    r16.0<0;1,0>:d                  
(W)     mov (1|M0)               r10.0<2>:d    r17.0<0;1,0>:d                  
(W)     mov (2|M0)               r40.0<1>:ud   r2.6<1;1,0>:ud                  
(W)     mov (1|M0)               r9.0<2>:d     r21.0<0;1,0>:d                  
(W)     mov (2|M0)               r41.0<1>:ud   r7.2<1;1,0>:ud                  
(W)     mov (1|M0)               r2.0<2>:d     r32.0<0;1,0>:d                  
(W)     add3 (1|M0)              r12.3<2>:ud   r15.0<0;0>:ud     r12.1<0;0>:ud     r114.1<0>:ud    
(W)     add3 (1|M0)              r16.3<2>:ud   r18.0<0;0>:ud     r12.1<0;0>:ud     r113.7<0>:ud    
(W)     add3 (1|M0)              r10.1<2>:ud   r22.0<0;0>:ud     r12.1<0;0>:ud     r113.5<0>:ud    
(W)     add3 (1|M0)              r9.1<2>:ud    r30.0<0;0>:ud     r12.1<0;0>:ud     r113.3<0>:ud    
(W)     add3 (1|M0)              r8.1<2>:ud    r31.0<0;0>:ud     r12.1<0;0>:ud     r113.1<0>:ud    
(W)     add3 (1|M0)              r2.1<2>:ud    r35.0<0;0>:ud     r12.1<0;0>:ud     r95.7<0>:ud     
(W)     mov (1|M0)               r2.4<2>:d     r33.0<0;1,0>:d                  
(W)     mov (1|M0)               r8.0<2>:d     r29.0<0;1,0>:d                  
(W)     add3 (1|M0)              r2.5<2>:ud    r38.0<0;0>:ud     r12.1<0;0>:ud     r95.5<0>:ud     
(W)     add3 (1|M0)              r2.7<2>:ud    r39.0<0;0>:ud     r12.1<0;0>:ud     r95.3<0>:ud     
(W)     mov (1|M0)               r2.6<2>:d     r36.0<0;1,0>:d                  
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r28      r37     null:0  0x0            0x0210C580           {$13} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r17      r40     null:0  0x0            0x0210C580           {$14} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r48      r41     null:0  0x0            0x0210C580           {$15} // wr:1+0, rd:1; load.ugm.d32x8t.a64
(W)     mov (2|M0)               r7.0<1>:ud    r12.2<1;1,0>:ud                  {I@7}
(W)     mov (2|M0)               r14.0<1>:ud   r16.2<1;1,0>:ud                  {I@7}
(W)     mov (2|M0)               r15.0<1>:ud   r10.0<1;1,0>:ud                  {I@7}
(W)     mov (2|M0)               r18.0<1>:ud   r9.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r22.0<1>:ud   r2.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r21.0<1>:ud   r8.0<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r29.0<1>:ud   r2.4<1;1,0>:ud                   {I@7}
(W)     mov (2|M0)               r30.0<1>:ud   r2.6<1;1,0>:ud                   {I@7}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r32      r7      null:0  0x0            0x0210C580           {A@7,$0} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r33      r14     null:0  0x0            0x0210C580           {A@7,$1} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r36      r15     null:0  0x0            0x0210C580           {A@6,$2} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$13.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r37      r18     null:0  0x0            0x0210C580           {A@5,$3} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r16      r22     null:0  0x0            0x0210C580           {A@4,$4} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r12      r21     null:0  0x0            0x0210C580           {A@3,$5} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        sync.nop                             null                             {Compacted,$14.src}
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r40      r29     null:0  0x0            0x0210C580           {A@2,$6} // wr:1+0, rd:1; load.ugm.d32x8t.a64
// Load eight activations of one token into one register, shared by all lanes.
(W)     send.ugm (1|M0)          r9       r30     null:0  0x0            0x0210C580           {A@1,$7} // wr:1+0, rd:1; load.ugm.d32x8t.a64
        shr (8|M0)               r8.0<1>:ud    r60.0<1;1,0>:ud   2:w              
        shr (8|M0)               acc0.0<1>:ud  r70.0<1;1,0>:ud   4:w              
        and (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     808464432:d               {I@2}
        shr (8|M0)               r41.0<1>:ud   r61.0<1;1,0>:ud   2:w               {$15.src}
        bfn.0xF8 (8|M0)          r8.0<1>:ud    acc0.0<1;0>:ud    r95.1<0;0>:ud     r8.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               acc0.0<1>:ud  r71.0<1;1,0>:ud   4:w              
        add (8|M0)               r38.0<1>:d    r8.0<1;1,0>:d     1616928864:d               {I@2}
        and (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    808464432:d              
        sync.nop                             null                             {Compacted,$0.src}
        xor (8|M0)               r7.0<2>:b     r38.0<4;1,0>:b    -128:w               {I@2}
        xor (8|M0)               r15.0<2>:b    r38.1<4;1,0>:b    -128:w               {$2.src}
        sync.nop                             null                             {Compacted,$3.src}
        mov (8|M0)               r18.0<4>:ub   r7.0<2;1,0>:ub                   {I@2}
        xor (8|M0)               r10.0<2>:b    r38.2<4;1,0>:b    -128:w              
        bfn.0xF8 (8|M0)          r41.0<1>:ud   acc0.0<1;0>:ud    r95.1<0;0>:ud     r41.0<1>:ud      // s0&s1|s2
        mov (8|M0)               r8.0<4>:ub    r15.0<2;1,0>:ub                  {I@4}
        sync.nop                             null                             {Compacted,$7.src}
        mov (8|M0)               r30.0<1>:f    r18.0<4;1,0>:b                   {I@4}
        xor (8|M0)               r7.0<2>:b     r38.3<4;1,0>:b    -128:w              
        mov (8|M0)               r35.0<4>:ub   r10.0<2;1,0>:ub                  {I@4}
        add (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    1616928864:d               {I@4}
        mov (8|M0)               r54.0<1>:f    r8.0<4;1,0>:b                    {I@4}
        mov (8|M0)               r50.0<4>:ub   r7.0<2;1,0>:ub                   {I@3}
        mov (8|M0)               r55.0<1>:f    r35.0<4;1,0>:b                   {I@3}
        mov (8|M0)               r39.0<1>:d    r41.0<1;1,0>:d                   {I@2}
        xor (8|M0)               r8.0<2>:b     r41.0<4;1,0>:b    -128:w               {F@2}
        mov (8|M0)               r58.0<1>:f    r50.0<4;1,0>:b                   {I@3}
        xor (8|M0)               r35.0<2>:b    r39.1<4;1,0>:b    -128:w               {A@2}
        xor (8|M0)               r50.0<2>:b    r39.2<4;1,0>:b    -128:w               {F@1}
        mov (8|M0)               r52.0<4>:ub   r35.0<2;1,0>:ub                  {I@2}
        mad (8|M0)               acc0.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r28.0<0>:f       {Compacted,$13.dst}
        mad (8|M0)               acc1.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r17.0<0>:f       {Compacted,$14.dst}
        mad (8|M0)               acc3.0<1>:f   r95.2<0;0>:f      r78.0<1;0>:f      r48.0<0>:f       {Compacted,$15.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r90.0<1;0>:f      r28.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r90.0<1;0>:f      r17.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r90.0<1;0>:f      r48.1<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r98.0<1;0>:f      r28.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r98.0<1;0>:f      r17.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r98.0<1;0>:f      r48.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r95.2<0;0>:f      r30.0<1;0>:f      r32.0<0>:f       {Compacted,$0.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r32.1<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    acc0.0<1;0>:f     r66.0<1;0>:f      r28.3<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    acc1.0<1;0>:f     r66.0<1;0>:f      r17.3<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r66.0<1;0>:f      r48.3<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     acc2.0<1;0>:f     r55.0<1;0>:f      r32.2<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   r95.2<0;0>:f      r30.0<1;0>:f      r33.0<0>:f       {Compacted,$1.dst}
        mad (8|M0)               acc1.0<1>:f   r95.2<0;0>:f      r30.0<1;0>:f      r36.0<0>:f       {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   r95.2<0;0>:f      r30.0<1;0>:f      r37.0<0>:f       {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   r95.2<0;0>:f      r30.0<1;0>:f      r12.0<0>:f       {Compacted,$5.dst}
        mad (8|M0)               r46.0<1>:f    r95.2<0;0>:f      r30.0<1;0>:f      r16.0<0>:f       {Compacted,$4.dst}
        mad (8|M0)               r47.0<1>:f    r95.2<0;0>:f      r30.0<1;0>:f      r40.0<0>:f       {Compacted,$6.dst}
        mad (8|M0)               r29.0<1>:f    r95.2<0;0>:f      r30.0<1;0>:f      r9.0<0>:f        {Compacted,$7.dst}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r33.1<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r54.0<1;0>:f      r36.1<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r54.0<1;0>:f      r37.1<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r54.0<1;0>:f      r12.1<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r46.0<1;0>:f      r54.0<1;0>:f      r16.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r43.0<1>:f    r47.0<1;0>:f      r54.0<1;0>:f      r40.1<0>:f       {Compacted,F@7}
        mad (8|M0)               r44.0<1>:f    r29.0<1;0>:f      r54.0<1;0>:f      r9.1<0>:f        {Compacted,F@7}
        mov (8|M0)               r14.0<4>:ub   r8.0<2;1,0>:ub                  
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r55.0<1;0>:f      r33.2<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r55.0<1;0>:f      r36.2<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r55.0<1;0>:f      r37.2<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r55.0<1;0>:f      r12.2<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r42.0<1;0>:f      r55.0<1;0>:f      r16.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r43.0<1;0>:f      r55.0<1;0>:f      r40.2<0>:f       {Compacted,F@7}
        mad (8|M0)               r22.0<1>:f    r44.0<1;0>:f      r55.0<1;0>:f      r9.2<0>:f        {Compacted,F@7}
        mad (8|M0)               r47.0<1>:f    r51.0<1;0>:f      r6.0<1;0>:f       r28.4<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r41.0<1;0>:f      r6.0<1;0>:f       r17.4<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r31.0<1;0>:f      r6.0<1;0>:f       r48.4<0>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r7.0<1;0>:f       r58.0<1;0>:f      r32.3<0>:f       {Compacted,I@1}
        mov (8|M0)               r54.0<1>:f    r14.0<4;1,0>:b                  
        mad (8|M0)               r56.0<1>:f    acc0.0<1;0>:f     r58.0<1;0>:f      r33.3<0>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r58.0<1;0>:f      r36.3<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r58.0<1;0>:f      r37.3<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r58.0<1;0>:f      r12.3<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r29.0<1;0>:f      r58.0<1;0>:f      r16.3<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r21.0<1;0>:f      r58.0<1;0>:f      r40.3<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r22.0<1;0>:f      r58.0<1;0>:f      r9.3<0>:f        {Compacted}
        mov (8|M0)               r55.0<1>:f    r52.0<4;1,0>:b                  
        mad (8|M0)               r6.0<1>:f     r47.0<1;0>:f      r99.0<1;0>:f      r28.5<0>:f       {Compacted}
        mad (8|M0)               r51.0<1>:f    r49.0<1;0>:f      r99.0<1;0>:f      r17.5<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r10.0<1;0>:f      r99.0<1;0>:f      r48.5<0>:f       {Compacted}
        xor (8|M0)               r14.0<2>:b    r39.3<4;1,0>:b    -128:w              
        mad (8|M0)               acc0.0<1>:f   r8.0<1;0>:f       r54.0<1;0>:f      r32.4<0>:f       {Compacted}
        mov (8|M0)               r15.0<4>:ub   r50.0<2;1,0>:ub                 
        mad (8|M0)               r18.0<1>:f    r56.0<1;0>:f      r54.0<1;0>:f      r33.4<0>:f       {Compacted}
        mad (8|M0)               r35.0<1>:f    acc1.0<1;0>:f     r54.0<1;0>:f      r36.4<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    acc3.0<1;0>:f     r54.0<1;0>:f      r37.4<0>:f       {Compacted}
        mad (8|M0)               r45.0<1>:f    acc2.0<1;0>:f     r54.0<1;0>:f      r12.4<0>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r44.0<1;0>:f      r54.0<1;0>:f      r16.4<0>:f       {Compacted}
        mad (8|M0)               r47.0<1>:f    r57.0<1;0>:f      r54.0<1;0>:f      r40.4<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r41.0<1;0>:f      r54.0<1;0>:f      r9.4<0>:f        {Compacted}
        shr (8|M0)               r22.0<1>:ud   r92.0<1;1,0>:ud   r2.2<0;1,0>:d   
        mad (8|M0)               r10.0<1>:f    r6.0<1;0>:f       r34.0<1;0>:f      r28.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r21.0<1>:f    r51.0<1;0>:f      r34.0<1;0>:f      r17.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r8.0<1>:f     r7.0<1;0>:f       r34.0<1;0>:f      r48.6<0>:f       {Compacted,F@7}
        mad (8|M0)               r38.0<1>:f    acc0.0<1;0>:f     r55.0<1;0>:f      r32.5<0>:f       {Compacted}
        mov (8|M0)               r58.0<1>:f    r15.0<4;1,0>:b                   {I@2}
        mov (8|M0)               r30.0<4>:ub   r14.0<2;1,0>:ub                 
        mad (8|M0)               r39.0<1>:f    r18.0<1;0>:f      r55.0<1;0>:f      r33.5<0>:f       {Compacted}
        mad (8|M0)               r42.0<1>:f    r35.0<1;0>:f      r55.0<1;0>:f      r36.5<0>:f       {Compacted}
        mad (8|M0)               r43.0<1>:f    r29.0<1;0>:f      r55.0<1;0>:f      r37.5<0>:f       {Compacted}
        mad (8|M0)               r44.0<1>:f    r45.0<1;0>:f      r55.0<1;0>:f      r12.5<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r46.0<1;0>:f      r55.0<1;0>:f      r16.5<0>:f       {Compacted}
        mad (8|M0)               r6.0<1>:f     r47.0<1;0>:f      r55.0<1;0>:f      r40.5<0>:f       {Compacted}
        mad (8|M0)               r50.0<1>:f    r49.0<1;0>:f      r55.0<1;0>:f      r9.5<0>:f        {Compacted}
        mov (8|M0)               r2.0<1>:f     r22.0<4;1,0>:b                   {I@2}
        mad (8|M0)               acc1.0<1>:f   r10.0<1;0>:f      r3.0<1;0>:f       r28.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r21.0<1;0>:f      r3.0<1;0>:f       r17.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r8.0<1;0>:f       r3.0<1;0>:f       r48.7<0>:f       {Compacted}
        mad (8|M0)               r7.0<1>:f     r38.0<1;0>:f      r58.0<1;0>:f      r32.6<0>:f       {Compacted}
        mov (8|M0)               r54.0<1>:f    r30.0<4;1,0>:b                   {I@1}
        mad (8|M0)               acc0.0<1>:f   r39.0<1;0>:f      r58.0<1;0>:f      r33.6<0>:f       {Compacted}
        mad (8|M0)               r15.0<1>:f    r42.0<1;0>:f      r58.0<1;0>:f      r36.6<0>:f       {Compacted}
        mad (8|M0)               r18.0<1>:f    r43.0<1;0>:f      r58.0<1;0>:f      r37.6<0>:f       {Compacted}
        mad (8|M0)               r29.0<1>:f    r44.0<1;0>:f      r58.0<1;0>:f      r12.6<0>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    r41.0<1;0>:f      r58.0<1;0>:f      r16.6<0>:f       {Compacted}
        mad (8|M0)               r34.0<1>:f    r6.0<1;0>:f       r58.0<1;0>:f      r40.6<0>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r50.0<1;0>:f      r58.0<1;0>:f      r9.6<0>:f        {Compacted}
        mad (8|M0)               r3.0<1>:f     r19.0<1;0>:f      acc1.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r8.0<1>:f     r11.0<1;0>:f      acc3.0<1;0>:f     r27.0<1>:f       {Compacted}
        mad (8|M0)               r17.0<1>:f    r20.0<1;0>:f      acc2.0<1;0>:f     r27.0<1>:f       {Compacted}
        mul (8|M0)               r30.0<1>:f    r94.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc1.0<1>:f   r7.0<1;0>:f       r54.0<1;0>:f      r32.7<0>:f       {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r54.0<1;0>:f      r33.7<0>:f       {Compacted}
        mad (8|M0)               acc3.0<1>:f   r15.0<1;0>:f      r54.0<1;0>:f      r36.7<0>:f       {Compacted}
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r54.0<1;0>:f      r37.7<0>:f       {Compacted}
        mad (8|M0)               r41.0<1>:f    r29.0<1;0>:f      r54.0<1;0>:f      r12.7<0>:f       {Compacted}
        mad (8|M0)               r49.0<1>:f    r31.0<1;0>:f      r54.0<1;0>:f      r16.7<0>:f       {Compacted}
        mad (8|M0)               r56.0<1>:f    r34.0<1;0>:f      r54.0<1;0>:f      r40.7<0>:f       {Compacted}
        mad (8|M0)               r57.0<1>:f    r10.0<1;0>:f      r54.0<1;0>:f      r9.7<0>:f        {Compacted}
        mad (8|M0)               r105.0<1>:f   r23.0<1;0>:f      acc1.0<1;0>:f     r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r106.0<1>:f   r13.0<1;0>:f      acc0.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r107.0<1>:f   r24.0<1;0>:f      acc3.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r108.0<1>:f   r25.0<1;0>:f      acc2.0<1;0>:f     r30.0<1>:f       {Compacted}
        mad (8|M0)               r109.0<1>:f   r26.0<1;0>:f      r41.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r110.0<1>:f   r3.0<1;0>:f       r49.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r111.0<1>:f   r8.0<1;0>:f       r56.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
        mad (8|M0)               r112.0<1>:f   r17.0<1;0>:f      r57.0<1;0>:f      r30.0<1>:f       {Compacted,F@7}
// Next octet.
(~f0.1) goto (8|M0)                          L10056                  L10056                
L10032:
(W)     add (1|M0)               r95.0<1>:d    r95.0<0;1,0>:d    1:w               {Compacted}
(W)     jmpi                                 L1952                                
L10056:
        join (8|M0)                          L10136                                
L10072:
// Next half.
(W)     cmp (8|M0)    (eq)f0.0   null<1>:d     r114.5<0;1,0>:d   0:w              
(~f0.0) goto (8|M0)                          L10136                  L10136                
L10104:
(W)     add (1|M0)               r114.5<1>:d   r114.5<0;1,0>:d   1:w              
(W)     jmpi                                 L1712                                
L10136:
        join (8|M0)                          L10152                                
L10152:
// gates[t][stream][channel] = sum t: SLM byte (t * 128 + stream * 32 + channel) * 4.
(W)     shl (1|M0)               r2.0<1>:d     r117.2<0;1,0>:d   7:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r126.0<1;1,0>:d   2:w               {Compacted,F@2}
        add (8|M0)               r3.0<1>:d     r2.0<0;1,0>:d     r8.0<1;1,0>:d    {Compacted,I@1}
        add3 (8|M0)              r6.0<1>:d     r2.0<0;0>:d       r8.0<1;0>:d       512:w              
// Store gates[0][stream][channel].
        send.slm (8|M0)          null     r3      r105:1  0x0            0x02000504           {A@2,$8} // wr:1+1, rd:0; store.slm.d32.a32
        add3 (8|M0)              r7.0<1>:d     r2.0<0;0>:d       r8.0<1;0>:d       1024:w              
        add3 (8|M0)              r9.0<1>:d     r2.0<0;0>:d       r8.0<1;0>:d       1536:w              
        add3 (8|M0)              r10.0<1>:d    r2.0<0;0>:d       r8.0<1;0>:d       2048:w              
        add3 (8|M0)              r11.0<1>:d    r2.0<0;0>:d       r8.0<1;0>:d       2560:w              
        add3 (8|M0)              r12.0<1>:d    r2.0<0;0>:d       r8.0<1;0>:d       3072:w              
        add3 (8|M0)              r3.0<1>:d     r2.0<0;0>:d       r8.0<1;0>:d       3584:w               {$8.src}
// Store gates[t][stream][channel], t = 1..7.
        send.slm (8|M0)          null     r6      r106:1  0x0            0x02000504           {A@7,$9} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r7      r107:1  0x0            0x02000504           {A@6,$10} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r9      r108:1  0x0            0x02000504           {A@5,$11} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r10     r109:1  0x0            0x02000504           {A@4,$12} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r11     r110:1  0x0            0x02000504           {A@3,$13} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r12     r111:1  0x0            0x02000504           {A@2,$14} // wr:1+1, rd:0; store.slm.d32.a32
// Store gates[t][stream][channel].
        send.slm (8|M0)          null     r3      r112:1  0x0            0x02000504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.src}
// SLM fence, then the barrier: every gate is written.
(W)     send.slm (1|M0)          r6       r93     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r13.2<1>:f    0.0:f                               {Compacted}
(W)     mov (2|M0)               r13.10<1>:ub  r93.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r6.0<1;1,0>:ud                   {$0.dst}
// Signal the work-group barrier and wait for it.
(W)     send.gtwy (1|M0)         null     r13     null:0  0x0            0x02000004           {A@2,$1} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Mix: work-item i takes channel c0 + i % 32 of tokens i / 32 (below) and i / 32 + 4 (L14160), if live.
        mov (8|M0)               r42.0<1>:d    r1.0<1;1,0>:uw                  
(W)     mov (1|M0)               r117.0<1>:d   31:w                              
        shr (8|M0)               r56.0<1>:ud   r42.0<1;1,0>:ud   5:w               {I@2}
        sync.nop                             null                             {Compacted,$12.src}
        bfn.0xEA (8|M0)          r10.0<1>:ud   r117.3<0;0>:ud    r42.0<1;0>:ud     r117.0<0>:ud     {I@2} // s0|s1&s2
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r56.0<1;1,0>:ud   r117.4<0;1,0>:ud {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        shl (8|M0)               r7.0<1>:d     r10.0<1;1,0>:d    2:w               {Compacted,I@2}
        shr (8|M0)               r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        addc (8|M0)              r39.0<1>:ud   r7.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        and (8|M0)               r64.0<1>:d    r42.0<1;1,0>:d    31:w               {Compacted}
        add3 (8|M0)              r127.0<1>:ud  acc0.0<1;0>:ud    r10.0<1;0>:ud     r4.5<0>:ud       {I@3}
        addc (8|M0)              r63.0<1>:ud   r7.0<1;1,0>:ud    r5.2<0;1,0>:ud   {AccWrEn,Compacted}
        add3 (8|M0)              r62.0<1>:ud   acc0.0<1;0>:ud    r10.0<1;0>:ud     r5.3<0>:ud      
(~f1.0) goto (8|M0)                          L17120                  L17120                
// First token: normed = (residual * norm) * w per stream, sum += normed / (1 + exp(-gate)), in stream order.
L10704:
        add (8|M0)               r2.0<1>:d     r117.1<0;1,0>:d   r56.0<1;1,0>:d   {Compacted}
        bfn.0xEA (8|M0)          r9.0<1>:ud    r117.3<0;0>:ud    r42.0<1;0>:ud     r117.0<0>:ud     {$11.src} // s0|s1&s2
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@2}
(W)     mov (1|M0)               r117.5<1>:d   r5.0<0;1,0>:d                   
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r5.10<0;1,0>:uw  {I@2}
        mach (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r11.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted,$13.src}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r13.0<1>:d    r9.0<1;1,0>:d     2:w               {Compacted,$1.src}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r17.0<1>:d    r3.0<1;1,0>:d     1:w               {Compacted}
        addc (8|M0)              r10.0<1>:ud   r39.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r22.0<1>:d    r5.5<0;1,0>:d     r9.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r12.0<1>:ud   r11.0<1;1,0>:ud   r117.5<0;1,0>:ud {AccWrEn,Compacted,$14.src}
        shl (8|M0)               r11.0<1>:d    r22.0<1;1,0>:d    2:w               {Compacted,I@3}
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r17.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        mach (8|M0)              r20.0<1>:ud   r17.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r5.5<0;1,0>:d     1:w              
        mov (8|M0)               r19.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r30.0<1>:d    r5.7<0;1,0>:d     r9.0<1;1,0>:d    {Compacted,I@2}
        shl (8|M0)               r8.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r28.0<1>:d    r30.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r21.0<1>:ud   r39.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r29.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r24.0<1>:ud   r11.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r33.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r25.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        mach (8|M0)              r27.0<1>:ud   r13.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r36.0<1>:d    r20.0<1;1,0>:d    2:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        shl (8|M0)               r17.0<1>:d    r26.0<1;1,0>:d    2:w               {Compacted,I@2}
        shl (8|M0)               r61.0<1>:d    r64.0<1;1,0>:d    2:w               {Compacted}
        addc (8|M0)              r8.0<1>:ud    r39.0<1;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        shr (8|M0)               r17.0<1>:ud   r19.0<1;1,0>:ud   30:w              
        mov (8|M0)               r31.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r28.0<1;1,0>:ud   r4.6<0;1,0>:ud   {AccWrEn,Compacted}
(W)     mov (1|M0)               r117.3<1>:d   r5.1<0;1,0>:d                   
        mov (8|M0)               r32.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r29.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        mach (8|M0)              r35.0<1>:ud   r29.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r33.0<1>:d    r33.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r34.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (8|M0)                r36.0<1>:d    r36.0<1;1,0>:d    r17.0<1;1,0>:d   {Compacted,I@7}
        shr (8|M0)               r28.0<1>:ud   r3.0<1;1,0>:ud    30:w              
        shl (8|M0)               r6.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r17.0<1>:d    r56.0<1;1,0>:d    9:w               {Compacted}
        shr (8|M0)               r46.0<1>:ud   r9.0<1;1,0>:ud    30:w              
        mad (8|M0)               r19.0<1>:d    r9.0<1;0>:d       r5.5<0;0>:d       3:w              
        shl (8|M0)               r13.0<1>:d    r35.0<1;1,0>:d    2:w               {Compacted}
        add3 (8|M0)              r37.0<1>:ud   r14.0<1;0>:ud     r127.0<1;0>:ud    r33.0<1>:ud     
        shr (8|M0)               r3.0<1>:ud    r34.0<1;1,0>:ud   30:w              
        add3 (8|M0)              r44.1<2>:ud   r15.0<1;0>:ud     r28.0<1;0>:ud     r117.3<0>:ud     {I@7}
        addc (8|M0)              r14.0<1>:ud   r39.0<1;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@7}
        mov (8|M0)               r44.0<2>:d    r12.0<1;1,0>:d                  
        or (8|M0)                r12.0<1>:d    r17.0<1;1,0>:d    r61.0<1;1,0>:d   {Compacted,I@7}
        add3 (8|M0)              r7.0<1>:ud    r23.0<1;0>:ud     r127.0<1;0>:ud    r36.0<1>:ud     
        add3 (8|M0)              r118.1<2>:ud  r18.0<1;0>:ud     r46.0<1;0>:ud     r4.7<0>:ud       {I@7}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r18      r12     null:0  0x0            0x02100500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r9.0<1>:d     r19.0<1;1,0>:d    2:w               {Compacted}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r118.0<2>:d   r16.0<1;1,0>:d                  
        or (8|M0)                r16.0<1>:d    r12.0<1;1,0>:d    128:w               {Compacted}
        shr (8|M0)               r22.0<1>:ud   r22.0<1;1,0>:ud   30:w              
        shl (8|M0)               r40.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r38.0<1>:ud   r26.0<1;1,0>:ud   30:w              
        addc (8|M0)              r3.0<1>:ud    r9.0<1;1,0>:ud    r4.6<0;1,0>:ud   {AccWrEn,Compacted,I@7}
        mov (8|M0)               r26.1<2>:ud   r7.0<1;1,0>:ud                  
        or (8|M0)                r9.0<1>:d     r12.0<1;1,0>:d    256:w               {Compacted}
        add3 (8|M0)              r7.0<1>:ud    r6.0<1;0>:ud      r127.0<1;0>:ud    r13.0<1>:ud      {I@7}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r6       r16     null:0  0x0            0x02100500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r28.1<2>:ud   r25.0<1;0>:ud     r22.0<1;0>:ud     r4.7<0>:ud      
// Load one stream's gate from SLM.
        send.slm (8|M0)          r22      r9      null:0  0x0            0x02100500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32.a32
        or (8|M0)                r40.0<1>:d    r40.0<1;1,0>:d    r38.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r26.0<2>:d    r21.0<1;1,0>:d                  
        shr (8|M0)               r30.0<1>:ud   r30.0<1;1,0>:ud   30:w              
        or (8|M0)                r13.0<1>:d    r12.0<1;1,0>:d    384:w               {Compacted}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r23      r26     null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r42.1<2>:ud   r37.0<1;1,0>:ud                 
        mov (8|M0)               r26.1<2>:ud   r7.0<1;1,0>:ud                   {$5.src}
        mov (8|M0)               r42.0<2>:d    r10.0<1;1,0>:d                  
        mul (8|M0)               acc2.0<1>:f   r18.0<1;1,0>:f    -1.442695e+00:f               {$2.dst}
        add3 (8|M0)              r10.0<1>:ud   r31.0<1;0>:ud     r127.0<1;0>:ud    r40.0<1>:ud     
        add3 (8|M0)              r36.1<2>:ud   r32.0<1;0>:ud     r30.0<1;0>:ud     r4.7<0>:ud       {I@6}
        mov (8|M0)               r36.0<2>:d    r11.0<1;1,0>:d                  
// Load one stream's gate from SLM.
        send.slm (8|M0)          r11      r13     null:0  0x0            0x02100500           {A@1,$6} // wr:1+0, rd:1; load.slm.d32.a32
(W)     mov (1|M0)               r117.2<1>:f   0xBF317200:f                              
        shr (8|M0)               r19.0<1>:ud   r19.0<1;1,0>:ud   30:w              
        mov (8|M0)               r26.0<2>:d    r14.0<1;1,0>:d                  
        rndz (8|M0)              r21.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        mov (8|M0)               r34.1<2>:ud   r10.0<1;1,0>:ud                 
        mul (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     -1.442695e+00:f               {$3.dst}
        mov (8|M0)               r34.0<2>:d    r8.0<1;1,0>:d                   
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
// Load the token's four norms (one 16-byte load).
        send.ugm (8|M0)          r47      r44     null:0  0x0            0x04403580           {$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r20      r42     null:0  0x0            0x04100580           {$8} // wr:2+0, rd:1; load.ugm.d32.a64
(W)     mov (1|M0)               r117.0<1>:f   0xB5BFBE8E:f                              
        mov (8|M0)               r28.0<2>:d    r24.0<1;1,0>:d                  
        mad (8|M0)               acc0.0<1>:f   -r18.0<1;0>:f     r21.0<1;0>:f      r117.2<0>:f      {Compacted,A@2}
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted}
        add3 (8|M0)              r24.1<2>:ud   r8.0<1;0>:ud      r19.0<1;0>:ud     r4.7<0>:ud      
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    -1.442695e+00:f               {$4.dst}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r15      r118    null:0  0x0            0x04100580           {$9} // wr:2+0, rd:1; load.ugm.d32.a64
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r10      r26     null:0  0x0            0x04100580           {$10} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r24.0<2>:d    r3.0<1;1,0>:d                   
        rndz (8|M0)              r9.0<1>:f     acc1.0<1;1,0>:f                  {Compacted}
        mad (8|M0)               acc1.0<1>:f   -r6.0<1;0>:f      r16.0<1;0>:f      r117.2<0>:f      {Compacted,F@3}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r21.0<1;0>:f      r117.0<0>:f      {Compacted}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r17      r34     null:0  0x0            0x04100580           {$11} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,I@3}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r60      r28     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mul (8|M0)               acc2.0<1>:f   r11.0<1;1,0>:f    -1.442695e+00:f               {$6.dst}
        mad (8|M0)               acc3.0<1>:f   -r22.0<1;0>:f     r9.0<1;0>:f       r117.2<0>:f      {Compacted,F@4}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r117.0<0>:f      {Compacted}
        mul (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f               {I@1}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r59      r36     null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r58      r24     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        math.exp (8|M0)          r13.0<1>:f    r21.0<1;1,0>:f                   {$15}
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     r9.0<1;0>:f       r117.0<0>:f      {Compacted}
        mul (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        rndz (8|M0)              r24.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,$14.src}
        math.exp (8|M0)          r25.0<1>:f    r3.0<1;1,0>:f                    {@4,$0}
        cmp (8|M0)    (gt)f0.0   null<1>:f     r18.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$10.src}
        math.exp (8|M0)          r27.0<1>:f    r16.0<1;1,0>:f                   {$1}
        mul (8|M0)               r14.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r8.0<1>:f     r7.0<1;1,0>:f                    {@4,$2}
        mad (8|M0)               acc0.0<1>:f   -r11.0<1;0>:f     r24.0<1;0>:f      r117.2<0>:f      {Compacted,F@3}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r18.0<1;1,0>:f    -105.0:f              
        cmp (8|M0)    (gt)f1.0   null<1>:f     r6.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r26.0<1>:f    r9.0<1;1,0>:f                    {$3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc1.0<1>:f   r13.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,$15.dst}
        math.exp (8|M0)          r12.0<1>:f    r14.0<1;1,0>:f                   {@5,$4}
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r24.0<1;0>:f      r117.0<0>:f      {Compacted}
        cmp (8|M0)    (gt)f0.1   null<1>:f     r22.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r8.0<1;1,0>:f    {Compacted,$1.dst}
        add (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {$12.src}
(f0.0)  mov (8|M0)               r13.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.0   null<1>:f     r6.0<1;1,0>:f     -105.0:f              
        math.exp (8|M0)          r3.0<1>:f     r24.0<1;1,0>:f                   {$6}
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc0.0<1>:f   r26.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r16.0<1>:f    r28.0<1;1,0>:f                   {@5,$15}
(~f1.1) sel (8|M0)               r7.0<1>:f     r13.0<1;1,0>:f    inf:f               {F@4}
(f1.0)  mov (8|M0)               r27.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f1.1   null<1>:f     r22.0<1;1,0>:f    -105.0:f              
        add (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
        cmp (8|M0)    (gt)f1.0   null<1>:f     r11.0<1;1,0>:f    105.0:f              
(~f0.0) sel (8|M0)               r8.0<1>:f     r27.0<1;1,0>:f    inf:f               {F@4}
(f0.1)  mov (8|M0)               r26.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$15.dst}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted,$6.dst}
        and (8|M0)    (eq)f0.0   r9.0<1>:d     r7.0<1;1,0>:d     2139095040:d               {F@3}
        cmp (8|M0)    (lt)f0.1   null<1>:f     r11.0<1;1,0>:f    -105.0:f              
(~f1.1) sel (8|M0)               r6.0<1>:f     r26.0<1;1,0>:f    inf:f               {F@3}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r8.0<1;1,0>:d     2139095040:d               {F@1}
        add (8|M0)               r3.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
(f1.0)  mov (8|M0)               r3.0<1>:f     1.0:f                              
        and (8|M0)    (eq)f1.0   null<1>:d     r7.0<1;1,0>:d     8388607:d               {F@1}
(W)     mov (1|M0)               r13.2<1>:hf   0x1:hf                             
(W)     mov (1|M0)               r5.14<1>:uw   f1.1<0;1,0>:uw                   {Compacted}
(~f0.1) sel (8|M0)               r14.0<1>:f    r3.0<1;1,0>:f     inf:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r9.0<1;1,0>:ud    0x64000000:ud              {A@1}
(W)     mov (1|M0)               r13.0<1>:f    0x4F800000:f                               {Compacted}
        cmp (8|M0)    (eq)f1.1   null<1>:d     r9.0<1;1,0>:d     0:w              
(f1.0)  sel (8|M0)               r19.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r5.14<0;1,0>:uw                  {I@4}
(f0.0)  sel (8|M0)               r16.0<1>:f    r13.0<0;1,0>:f    1.0:f               {F@1}
(f0.1)  mov (8|M0)               r16.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r12.0<1;1,0>:d    0:w               {F@1}
(f1.1)  sel (8|M0)               r11.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
(f1.0)  sel (8|M0)               r21.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        and (8|M0)    (eq)f1.1   r18.0<1>:d    r6.0<1;1,0>:d     2139095040:d              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r8.0<1;1,0>:d     8388607:d              
(W)     mov (1|M0)               r3.0<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r9.0<1>:uw    r13.2<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   r22.0<1>:d    r14.0<1;1,0>:d    2139095040:d              
(f1.0)  mov (8|M0)               r21.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r18.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.0)  sel (8|M0)               r24.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r3.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        and (8|M0)    (eq)f0.0   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f1.1)  sel (8|M0)               r26.0<1>:f    r13.0<0;1,0>:f    1.0:f              
(f1.0)  mov (8|M0)               r26.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.0<1>:uw    r3.1<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f0.1   null<1>:d     r18.0<1;1,0>:d    0:w              
(f0.0)  sel (8|M0)               r28.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.0   null<1>:d     r14.0<1;1,0>:d    8388607:d              
        or (8|M0)     (ne)f1.1   null<1>:uw    r11.0<1;1,0>:uw   r19.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r11.0<1>:f    r13.0<0;1,0>:f    1.0:f               {I@1}
(W)     mov (1|M0)               f1.0<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.0   null<1>:uw    r9.0<1;1,0>:uw    r24.0<1;1,0>:uw 
(f0.1)  sel (8|M0)               r27.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r3.2<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r22.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r3.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(W)     mov (1|M0)               f1.0<1>:uw    r3.2<0;1,0>:uw                   {I@3}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r22.0<1;1,0>:d    0:w               {Compacted}
(W)     mov (1|M0)               r3.3<1>:uw    f0.1<0;1,0>:uw                  
        mul (8|M0)               r25.0<1>:f    r7.0<1;1,0>:f     r16.0<1;1,0>:f   {Compacted}
(f1.0)  sel (8|M0)               r22.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.0<1>:uw    r3.3<0;1,0>:uw                   {I@2}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,$7.dst}
(W)     not (1|M0)               f1.1<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        or (8|M0)     (ne)f0.1   null<1>:uw    r27.0<1;1,0>:uw   r28.0<1;1,0>:uw 
(f0.0)  sel (8|M0)               r20.0<1>:uw   r13.2<0;1,0>:uw   0x0:uw              {F@1}
        mul (8|M0)               r29.0<1>:f    r8.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,$5.dst}
        math.inv (8|M0)          r25.0<1>:f    r25.0<1;1,0>:f                   {$0}
        mul (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,$9.dst}
(f1.0)  mov (8|M0)               r11.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.0   null<1>:uw    r20.0<1;1,0>:uw   r22.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.0<1>:uw    r3.0<0;1,0>:uw                   {F@1}
        mul (8|M0)               r30.0<1>:f    r6.0<1;1,0>:f     r26.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r29.0<1>:f    r29.0<1;1,0>:f                   {$1}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted,$12.dst}
        mul (8|M0)               acc2.0<1>:f   r17.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$11.dst}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r18.0<1;1,0>:f    r7.0<1;1,0>:f   
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.10<0;1,0>:uw  {F@3}
        mul (8|M0)               r13.0<1>:f    r10.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,$0.dst}
        mul (8|M0)               r15.0<1>:f    r14.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r30.0<1>:f    r30.0<1;1,0>:f                   {$2}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     r9.0<1;1,0>:f     r8.0<1;1,0>:f    {I@4}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted,$13.dst}
        mach (8|M0)              r24.0<1>:ud   r2.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$1.dst}
        sync.nop                             null                             {Compacted,$14.dst}
        mul (8|M0)               acc3.0<1>:f   r13.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r25.0<1>:f    r25.0<1;1,0>:f    r16.0<1;1,0>:f   {Compacted,F@6}
        math.inv (8|M0)          r15.0<1>:f    r15.0<1;1,0>:f                   {@6,$3}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc2.0<1;1,0>:f   r6.0<1;1,0>:f    {I@4}
        mov (8|M0)               r23.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f1.1)  mov (8|M0)               r25.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    acc2.0<1;1,0>:f  {A@1}
        mul (8|M0)               r29.0<1>:f    r29.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@6}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc3.0<1;1,0>:f   r14.0<1;1,0>:f  
        shl (8|M0)               r2.0<1>:d     r23.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r12.0<1>:f    r25.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.0)  mov (8|M0)               r29.0<1>:f    1.0:f                              
        shl (8|M0)               r13.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r15.0<1;1,0>:f    acc3.0<1;1,0>:f  {$3.dst}
        shr (8|M0)               r9.0<1>:ud    r23.0<1;1,0>:ud   30:w              
        mul (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r3.0<1>:ud    r63.0<1;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
(f0.1)  mov (8|M0)               r30.0<1>:f    1.0:f                              
        add (8|M0)               r57.0<1>:d    r56.0<1;1,0>:d    4:w               {Compacted}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r11.0<1;1,0>:f   {Compacted}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@3}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r30.0<1;1,0>:f   {Compacted,F@2}
(f0.0)  mov (8|M0)               r15.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r57.0<1;1,0>:ud   r117.4<0;1,0>:ud {I@3}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r62.0<1;0>:ud     r13.0<1>:ud      {I@3}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r15.0<1;1,0>:f   {Compacted,A@1}
        mov (8|M0)               r16.1<2>:ud   r7.0<1;1,0>:ud                  
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        mov (8|M0)               r16.0<2>:d    r3.0<1;1,0>:d                   
// Store mixed[token][c0 + channel] = sum / streams.
        send.ugm (8|M0)          null     r16     r11:1   0x0            0x04000584           {A@1,$4} // wr:2+1, rd:0; store.ugm.d32.a64
// Second token, if live: the same.
(~f0.1) goto (8|M0)                          L17120                  L17120                
L14160:
        add3 (8|M0)              r2.0<1>:d     r117.1<0;0>:d     r56.0<1;0>:d      4:w              
        shl (8|M0)               r3.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:ud  r3.0<1;1,0>:ud    r5.10<0;1,0>:uw  {I@1}
        mach (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        shl (8|M0)               r10.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        add (8|M0)               r13.0<1>:d    r3.0<1;1,0>:d     1:w               {Compacted}
        shl (8|M0)               r8.0<1>:d     r6.0<1;1,0>:d     2:w               {Compacted,I@2}
        add (8|M0)               r19.0<1>:d    r3.0<1;1,0>:d     2:w               {Compacted}
        addc (8|M0)              r9.0<1>:ud    r39.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r23.0<1>:d    r3.0<1;1,0>:d     3:w               {Compacted}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$4.src}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r117.5<0;1,0>:ud {AccWrEn,Compacted}
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r13.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        mach (8|M0)              r16.0<1>:ud   r13.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        shr (8|M0)               r13.0<1>:ud   r6.0<1;1,0>:ud    30:w              
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shl (8|M0)               r28.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,I@3}
        shl (8|M0)               r17.0<1>:d    r15.0<1;1,0>:d    2:w               {Compacted,I@2}
        addc (8|M0)              r18.0<1>:ud   r39.0<1;1,0>:ud   r17.0<1;1,0>:ud  {AccWrEn,Compacted,I@1}
        shl (8|M0)               r17.0<1>:d    r7.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r19.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        mach (8|M0)              r21.0<1>:ud   r19.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        or (8|M0)                r17.0<1>:d    r17.0<1;1,0>:d    r13.0<1;1,0>:d   {Compacted,I@4}
        mov (8|M0)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        shr (8|M0)               r19.0<1>:ud   r15.0<1;1,0>:ud   30:w              
        shl (8|M0)               r8.0<1>:d     r20.0<1;1,0>:d    2:w               {Compacted,I@2}
        add3 (8|M0)              r27.0<1>:ud   r11.0<1;0>:ud     r127.0<1;0>:ud    r17.0<1>:ud     
        addc (8|M0)              r10.0<1>:ud   r39.0<1;1,0>:ud   r8.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (8|M0)               r15.0<1>:d    r57.0<1;1,0>:d    9:w               {Compacted}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mul (8|M0)               acc0.0<1>:ud  r23.0<1;1,0>:ud   r5.10<0;1,0>:uw 
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    30:w              
        mach (8|M0)              r25.0<1>:ud   r23.0<1;1,0>:ud   r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        mov (8|M0)               r6.1<2>:ud    r27.0<1;1,0>:ud                  {I@7}
        add3 (8|M0)              r32.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r117.3<0>:ud     {I@3}
        mov (8|M0)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r6.0<2>:d     r9.0<1;1,0>:d                   
        or (8|M0)                r8.0<1>:d     r15.0<1;1,0>:d    r61.0<1;1,0>:d   {Compacted}
        mov (8|M0)               r32.0<2>:d    r12.0<1;1,0>:d                  
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r17      r6      null:0  0x0            0x04100580           {A@3,$5} // wr:2+0, rd:1; load.ugm.d32.a64
        sync.nop                             null                             {Compacted,$5.src}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r6       r8      null:0  0x0            0x02100500           {A@2,$6} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r16.0<1>:d    r25.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r3.0<1>:ud    r24.0<1;1,0>:ud   30:w              
        or (8|M0)                r7.0<1>:d     r8.0<1;1,0>:d     128:w               {Compacted}
// Load the token's four norms (one 16-byte load).
        send.ugm (8|M0)          r34      r32     null:0  0x0            0x04403580           {A@4,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        shl (8|M0)               r29.0<1>:d    r21.0<1;1,0>:d    2:w               {Compacted}
        shr (8|M0)               r30.0<1>:ud   r20.0<1;1,0>:ud   30:w              
        or (8|M0)                r28.0<1>:d    r28.0<1;1,0>:d    r19.0<1;1,0>:d   {Compacted}
        or (8|M0)                r15.0<1>:d    r8.0<1;1,0>:d     256:w               {Compacted}
        or (8|M0)                r16.0<1>:d    r16.0<1;1,0>:d    r3.0<1;1,0>:d    {Compacted,I@6}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r3       r7      null:0  0x0            0x02100500           {A@1,$8} // wr:1+0, rd:1; load.slm.d32.a32
        shl (8|M0)               r31.0<1>:d    r24.0<1;1,0>:d    2:w               {Compacted}
        or (8|M0)                r29.0<1>:d    r29.0<1;1,0>:d    r30.0<1;1,0>:d   {Compacted}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r30      r15     null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        add3 (8|M0)              r13.0<1>:ud   r22.0<1;0>:ud     r127.0<1;0>:ud    r28.0<1>:ud     
        addc (8|M0)              r11.0<1>:ud   r39.0<1;1,0>:ud   r31.0<1;1,0>:ud  {AccWrEn,Compacted}
        add3 (8|M0)              r9.0<1>:ud    r26.0<1;0>:ud     r127.0<1;0>:ud    r29.0<1>:ud     
        mov (8|M0)               r20.1<2>:ud   r13.0<1;1,0>:ud                  {I@3}
        mov (8|M0)               r20.0<2>:d    r18.0<1;1,0>:d                  
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r22.1<2>:ud   r9.0<1;1,0>:ud                   {I@4}
        mul (8|M0)               acc2.0<1>:f   r6.0<1;1,0>:f     -1.442695e+00:f               {$6.dst}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r19      r20     null:0  0x0            0x04100580           {A@3,$10} // wr:2+0, rd:1; load.ugm.d32.a64
        or (8|M0)                r20.0<1>:d    r8.0<1;1,0>:d     384:w               {Compacted,$10.src}
        mov (8|M0)               r22.0<2>:d    r10.0<1;1,0>:d                  
        add3 (8|M0)              r24.0<1>:ud   acc0.0<1;0>:ud    r127.0<1;0>:ud    r16.0<1>:ud     
        rndz (8|M0)              r16.0<1>:f    acc2.0<1;1,0>:f                  {Compacted,I@1}
        mul (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.442695e+00:f               {$8.dst}
// Load one stream's gate from SLM.
        send.slm (8|M0)          r10      r20     null:0  0x0            0x02100500           {$11} // wr:1+0, rd:1; load.slm.d32.a32
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r13      r22     null:0  0x0            0x04100580           {$12} // wr:2+0, rd:1; load.ugm.d32.a64
        mad (8|M0)               acc1.0<1>:f   -r6.0<1;0>:f      r16.0<1;0>:f      r117.2<0>:f      {Compacted,F@2}
        rndz (8|M0)              r21.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    -1.442695e+00:f               {$9.dst}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r12      r118    null:0  0x0            0x04100580           {$13} // wr:2+0, rd:1; load.ugm.d32.a64
        mov (8|M0)               r26.1<2>:ud   r24.0<1;1,0>:ud                 
        mad (8|M0)               acc2.0<1>:f   -r3.0<1;0>:f      r21.0<1;0>:f      r117.2<0>:f      {Compacted,F@2}
        mov (8|M0)               r26.0<2>:d    r11.0<1;1,0>:d                  
        rndz (8|M0)              r24.0<1>:f    acc0.0<1;1,0>:f                  {Compacted,I@2}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r16.0<1;0>:f      r117.0<0>:f      {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r21.0<1;0>:f      r117.0<0>:f      {Compacted}
        mad (8|M0)               acc2.0<1>:f   -r30.0<1;0>:f     r24.0<1;0>:f      r117.2<0>:f      {Compacted,F@3}
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f               {I@1}
// Load a residual value or a stream's w[s][c].
        send.ugm (8|M0)          r18      r26     null:0  0x0            0x04100580           {$14} // wr:2+0, rd:1; load.ugm.d32.a64
        math.exp (8|M0)          r9.0<1>:f     r16.0<1;1,0>:f                   {$15}
        mul (8|M0)               acc0.0<1>:f   r10.0<1;1,0>:f    -1.442695e+00:f               {$11.dst}
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   1.442695e+00:f              
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r117.0<0>:f      {Compacted}
        math.exp (8|M0)          r25.0<1>:f    r11.0<1;1,0>:f                   {@4,$0}
        cmp (8|M0)    (gt)f1.1   null<1>:f     r6.0<1;1,0>:f     105.0:f              
        sync.nop                             null                             {Compacted,$14.src}
        math.exp (8|M0)          r27.0<1>:f    r21.0<1;1,0>:f                   {$1}
        rndz (8|M0)              r20.0<1>:f    acc0.0<1;1,0>:f                  {Compacted}
        sync.nop                             null                             {Compacted,$12.src}
        math.exp (8|M0)          r22.0<1>:f    r8.0<1;1,0>:f                    {@4,$2}
        mul (8|M0)               r14.0<1>:f    acc1.0<1;1,0>:f   1.442695e+00:f              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r6.0<1;1,0>:f     -105.0:f              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r3.0<1;1,0>:f     105.0:f              
        math.exp (8|M0)          r7.0<1>:f     r24.0<1;1,0>:f                   {$3}
        sync.nop                             null                             {Compacted,$0.dst}
        mul (8|M0)               acc0.0<1>:f   r9.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   -r10.0<1;0>:f     r20.0<1;0>:f      r117.2<0>:f      {Compacted,F@5}
        math.exp (8|M0)          r23.0<1>:f    r14.0<1;1,0>:f                   {@5,$4}
        cmp (8|M0)    (lt)f1.0   null<1>:f     r3.0<1;1,0>:f     -105.0:f              
        sync.nop                             null                             {Compacted,$2.dst}
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,$1.dst}
        add (8|M0)               r9.0<1>:f     acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mad (8|M0)               acc0.0<1>:f   acc1.0<1;0>:f     r20.0<1;0>:f      r117.0<0>:f      {Compacted}
(f1.1)  mov (8|M0)               r9.0<1>:f     1.0:f                              
        cmp (8|M0)    (gt)f1.1   null<1>:f     r30.0<1;1,0>:f    105.0:f              
        sync.nop                             null                             {Compacted,$4.dst}
        mul (8|M0)               acc1.0<1>:f   r7.0<1;1,0>:f     r23.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   1.442695e+00:f              
(~f0.1) sel (8|M0)               r8.0<1>:f     r9.0<1;1,0>:f     inf:f               {F@5}
(f0.0)  mov (8|M0)               r27.0<1>:f    1.0:f                              
        cmp (8|M0)    (lt)f0.1   null<1>:f     r30.0<1;1,0>:f    -105.0:f              
        math.exp (8|M0)          r11.0<1>:f    r20.0<1;1,0>:f                   {$6}
        add (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r15.0<1>:f    r28.0<1;1,0>:f                   {@5,$8}
(~f1.0) sel (8|M0)               r6.0<1>:f     r27.0<1;1,0>:f    inf:f               {F@3}
(f1.1)  mov (8|M0)               r7.0<1>:f     1.0:f                              
        cmp (8|M0)    (gt)f0.0   null<1>:f     r10.0<1;1,0>:f    105.0:f              
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r8.0<1;1,0>:d     2139095040:d               {F@3}
(~f0.1) sel (8|M0)               r3.0<1>:f     r7.0<1;1,0>:f     inf:f               {F@2}
        and (8|M0)    (eq)f0.1   r9.0<1>:d     r6.0<1;1,0>:d     2139095040:d               {F@1}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               acc0.0<1>:f   r11.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$6.dst}
        cmp (8|M0)    (lt)f1.1   null<1>:f     r10.0<1;1,0>:f    -105.0:f              
(W)     mov (1|M0)               r15.0<1>:f    0x4F800000:f                               {Compacted}
        add (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   1.0:f               {Compacted}
(W)     mov (1|M0)               r5.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
(f0.0)  mov (8|M0)               r11.0<1>:f    1.0:f                              
(f1.0)  sel (8|M0)               r20.0<1>:f    r15.0<0;1,0>:f    1.0:f               {F@3}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r14.0<1;1,0>:ud   0x64000000:ud              {A@1}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r14.0<1;1,0>:d    0:w               {Compacted}
(~f1.1) sel (8|M0)               r16.0<1>:f    r11.0<1;1,0>:f    inf:f              
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                  {A@1}
(W)     mov (1|M0)               r15.2<1>:hf   0x1:hf                             
        and (8|M0)    (eq)f0.1   null<1>:d     r8.0<1;1,0>:d     8388607:d              
(f1.0)  mov (8|M0)               r20.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     0:w               {F@1}
(f0.0)  sel (8|M0)               r7.0<1>:uw    r15.2<0;1,0>:uw   0x0:uw             
(f1.1)  sel (8|M0)               r11.0<1>:f    r15.0<0;1,0>:f    1.0:f              
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r3.0<1;1,0>:d     2139095040:d              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r9.0<1;1,0>:ud    0x64000000:ud              {F@1}
(f0.1)  sel (8|M0)               r21.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r7.8<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
(f1.0)  sel (8|M0)               r14.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        and (8|M0)    (eq)f1.0   r22.0<1>:d    r16.0<1;1,0>:d    2139095040:d              
(f1.1)  mov (8|M0)               r11.0<1>:f    0x2F800000:f                              
        cmp (8|M0)    (ge)f1.1   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {A@1}
(f0.1)  sel (8|M0)               r23.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r7.9<1>:uw    f1.0<0;1,0>:uw                  
        and (8|M0)    (eq)f0.1   null<1>:d     r3.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r25.0<1>:f    r15.0<0;1,0>:f    1.0:f              
(f1.1)  mov (8|M0)               r25.0<1>:f    0x2F800000:f                              
(W)     mov (1|M0)               f1.1<1>:uw    r7.9<0;1,0>:uw                   {A@1}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r10.0<1;1,0>:d    0:w              
(f0.1)  sel (8|M0)               r27.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
        and (8|M0)    (eq)f0.1   null<1>:d     r16.0<1;1,0>:d    8388607:d              
        sync.nop                             null                             {Compacted,$7.dst}
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,$5.dst}
(f1.1)  sel (8|M0)               r17.0<1>:f    r15.0<0;1,0>:f    1.0:f              
(W)     mov (1|M0)               f1.1<1>:uw    r7.8<0;1,0>:uw                   {F@1}
        or (8|M0)     (ne)f1.1   null<1>:uw    r14.0<1;1,0>:uw   r23.0<1;1,0>:uw 
(f1.0)  sel (8|M0)               r26.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               r5.14<1>:uw   f0.1<0;1,0>:uw                   {Compacted}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r22.0<1;1,0>:ud   0x64000000:ud             
(W)     mov (1|M0)               r7.8<1>:uw    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               f1.1<1>:uw    r5.14<0;1,0>:uw                  {I@3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r7.0<1;1,0>:uw    r21.0<1;1,0>:uw 
        cmp (8|M0)    (eq)f0.1   null<1>:d     r22.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r10.0<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  sel (8|M0)               r22.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
(W)     mov (1|M0)               f1.1<1>:uw    r10.0<0;1,0>:uw                  {I@2}
        mul (8|M0)               r24.0<1>:f    r8.0<1;1,0>:f     r20.0<1;1,0>:f   {Compacted}
        or (8|M0)     (ne)f1.0   null<1>:uw    r26.0<1;1,0>:uw   r27.0<1;1,0>:uw 
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.1)  sel (8|M0)               r30.0<1>:uw   r15.2<0;1,0>:uw   0x0:uw             
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,$10.dst}
        mul (8|M0)               r28.0<1>:f    r6.0<1;1,0>:f     r11.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,$13.dst}
        math.inv (8|M0)          r24.0<1>:f    r24.0<1;1,0>:f                   {@4,$9}
(f1.1)  mov (8|M0)               r17.0<1>:f    0x2F800000:f                              
        or (8|M0)     (ne)f0.1   null<1>:uw    r30.0<1;1,0>:uw   r22.0<1;1,0>:uw  {I@1}
(W)     not (1|M0)               f1.1<1>:uw    r7.8<0;1,0>:uw                   {F@1}
        mul (8|M0)               r31.0<1>:f    r3.0<1;1,0>:f     r25.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        math.inv (8|M0)          r28.0<1>:f    r28.0<1;1,0>:f                   {$10}
        mul (8|M0)               r9.0<1>:f     acc1.0<1;1,0>:f   r60.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc2.0<1>:f   r13.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,$12.dst}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     r21.0<1;1,0>:f    r8.0<1;1,0>:f   
        mul (8|M0)               acc0.0<1>:ud  r2.0<1;1,0>:ud    r5.10<0;1,0>:uw  {F@3}
        mul (8|M0)               r10.0<1>:f    r18.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$14.dst}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,$9.dst}
        mul (8|M0)               r14.0<1>:f    r16.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        math.inv (8|M0)          r31.0<1>:f    r31.0<1;1,0>:f                   {$11}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     r9.0<1;1,0>:f     r6.0<1;1,0>:f    {I@4}
        mul (8|M0)               acc2.0<1>:f   acc2.0<1;1,0>:f   r59.0<1;1,0>:f   {Compacted}
        mach (8|M0)              r27.0<1>:ud   r2.0<1;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn,Compacted}
        mul (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r9.0<1;1,0>:f    {Compacted,$10.dst}
        mul (8|M0)               acc3.0<1>:f   r10.0<1;1,0>:f    r58.0<1;1,0>:f   {Compacted,F@6}
        mul (8|M0)               r24.0<1>:f    r24.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@6}
        math.inv (8|M0)          r14.0<1>:f    r14.0<1;1,0>:f                   {@6,$12}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc2.0<1;1,0>:f   r3.0<1;1,0>:f    {I@4}
        mov (8|M0)               r26.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(f0.0)  mov (8|M0)               r24.0<1>:f    1.0:f                              
        sync.nop                             null                             {Compacted,$11.dst}
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f  {A@1}
        mul (8|M0)               r28.0<1>:f    r28.0<1;1,0>:f    r11.0<1;1,0>:f   {Compacted,F@6}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc3.0<1;1,0>:f   r16.0<1;1,0>:f  
        shl (8|M0)               r2.0<1>:d     r26.0<1;1,0>:d    2:w               {Compacted}
        add (8|M0)               r12.0<1>:f    r24.0<1;1,0>:f    0.0:f               {Compacted,F@4}
(f1.1)  mov (8|M0)               r28.0<1>:f    1.0:f                              
        shl (8|M0)               r13.0<1>:d    r27.0<1;1,0>:d    2:w               {Compacted}
        mul (8|M0)               acc2.0<1>:f   r14.0<1;1,0>:f    acc3.0<1;1,0>:f  {$12.dst}
        shr (8|M0)               r9.0<1>:ud    r26.0<1;1,0>:ud   30:w              
        mul (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   r25.0<1;1,0>:f   {Compacted}
        addc (8|M0)              r3.0<1>:ud    r63.0<1;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,A@1}
        add (8|M0)               acc3.0<1>:f   r12.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
(f1.0)  mov (8|M0)               r31.0<1>:f    1.0:f                              
        mul (8|M0)               r14.0<1>:f    acc2.0<1;1,0>:f   r17.0<1;1,0>:f   {Compacted}
        or (8|M0)                r13.0<1>:d    r13.0<1;1,0>:d    r9.0<1;1,0>:d    {Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add (8|M0)               acc2.0<1>:f   acc3.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted,F@2}
(f0.1)  mov (8|M0)               r14.0<1>:f    1.0:f                              
        add3 (8|M0)              r8.0<1>:ud    acc0.0<1;0>:ud    r62.0<1;0>:ud     r13.0<1>:ud      {I@2}
        add (8|M0)               acc0.0<1>:f   acc2.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted,A@1}
        mov (8|M0)               r18.1<2>:ud   r8.0<1;1,0>:ud                  
        mul (8|M0)               r11.0<1>:f    acc0.0<1;1,0>:f   0.25:f               {Compacted}
        mov (8|M0)               r18.0<2>:d    r3.0<1;1,0>:d                   
// Store mixed[token + 4][c0 + channel].
        send.ugm (8|M0)          null     r18     r11:1   0x0            0x04000584           {A@1,$13} // wr:2+1, rd:0; store.ugm.d32.a64
L17120:
        join (8|M0)                          L17136                                
L17136:
(W)     mov (8|M0)               r127.0<1>:f   r93.0<1;1,0>:f                   {Compacted}
// End of thread.
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L17160:
(W)     mov (16|M0)              null<1>:ud    0xA75EDA00:ud                             
(W)     mov (16|M0)              null<1>:ud    0xAA41046F:ud                             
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
