L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.dc0 (8|M0)          r2       r127    null:0  0x0            0x022843FD           {$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r1.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     sync.allrd                           null                            
(W)     sync.allwr                           null                            
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (1|M0)               r125.0<1>:d   r1.7<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               r125.1<1>:d   r1.1<0;1,0>:d     24:w               {Compacted}
(W)     shl (1|M0)               r2.0<1>:d     r1.6<0;1,0>:d     7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r1.8<0;1,0>:ub    4:w              
(W)     add (1|M0)               r125.2<1>:d   r2.0<0;1,0>:d     r2.1<0;1,0>:d    {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.2<0;1,0>:d                   
(W)     shl (1|M0)               r121.0<1>:d   r125.0<0;1,0>:d   2:w               {Compacted,I@6}
(W)     sync.nop                             null                             {Compacted,I@1}
(W) add (1|M0) r121.0<1>:ud r121.0<0;1,0>:ud 3072:uw
        sync.nop null {I@1}
(W)     send.ugm (1|M0)          r122     r121    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W) and (1|M0) r125.0<1>:ud r122.0<0;1,0>:ud 255:uw {$0.dst}
(W) shr (1|M0) r125.1<1>:ud r122.0<0;1,0>:ud 8:uw
(W) shl (1|M0) r121.0<1>:ud r125.0<0;1,0>:ud 2:uw {I@2}
(W) and (1|M0) r125.1<1>:ud r125.1<0;1,0>:ud 2047:uw {I@2}
(W) shr (1|M0) r125.3<1>:ud r122.0<0;1,0>:ud 19:uw
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r125.1<0;1,0>:ud  r125.3<0;1,0>:ud {I@1}
(W&~f0.0) jmpi                               L14800                                
L296:
(W)     add (1|M0)               r2.0<1>:d     r125.3<0;1,0>:d   -r125.1<0;1,0>:d
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     7:w               {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     sel (1|M0)    (lt)f0.0   r125.4<1>:ud  r2.0<0;1,0>:ud    3:w               {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r3.4<0;1,0>:d                   
(W)     sync.nop                             null                             {Compacted,I@1}
(W)     send.ugm (1|M0)          r122     r121    null:0  a0.0        0x22108500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32x1t.a32.bss[a0.0]
(W)     add (1|M0)               r2.0<1>:d     r122.0<0;1,0>:d   r125.1<0;1,0>:d  {Compacted,$0.dst}
(W)     shl (1|M0)               r3.7<1>:d     r2.4<0;1,0>:d     1:w              
(W)     mul (1|M0)               r127.0<1>:d   r2.0<0;1,0>:d     r3.14<0;1,0>:uw  {I@1}
(W)     mul (1|M0)               r127.1<1>:d   r2.0<0;1,0>:d     r3.15<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r125.7<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@1}
(W)     shl (1|M0)               r3.6<1>:d     r2.4<0;1,0>:d     4:w              
(W)     shr (1|M0)               r126.0<1>:ud  r2.4<0;1,0>:ud    8:w              
(W)     mul (1|M0)               r126.0<1>:d   r126.0<0;1,0>:d   1152:w               {Compacted,I@1}
(W)     mul (1|M0)               r127.0<1>:d   r125.0<0;1,0>:d   r2.10<0;1,0>:uw 
(W)     mul (1|M0)               r127.1<1>:d   r125.0<0;1,0>:d   r2.11<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r125.2<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.0<1>:ud    r2.0<0;1,0>:ud    3:w               {I@1}
(W)     mul (1|M0)               r127.0<1>:d   r2.0<0;1,0>:d     r126.0<0;1,0>:uw {I@1}
(W)     mul (1|M0)               r127.1<1>:d   r2.0<0;1,0>:d     r126.1<0;1,0>:uw
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r126.1<1>:d   r127.0<0;1,0>:d   r127.1<0;1,0>:d  {I@1}
(W)     add (1|M0)               r126.1<1>:d   r126.1<0;1,0>:d   r2.7<0;1,0>:d    {I@1}
(W)     mul (1|M0)               r127.0<1>:d   r125.0<0;1,0>:d   r2.12<0;1,0>:uw 
(W)     mul (1|M0)               r127.1<1>:d   r125.0<0;1,0>:d   r2.13<0;1,0>:uw 
(W)     shl (1|M0)               r127.1<1>:d   r127.1<0;1,0>:d   16:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r127.0<0;1,0>:d   r127.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r125.1<0;1,0>:d  {Compacted,I@1}
(W)     shl (1|M0)               r126.2<1>:d   r2.0<0;1,0>:d     2:w               {Compacted,I@1}
(W)     shl (1|M0)               r126.3<1>:d   r2.5<0;1,0>:d     2:w              
(W)     shr (1|M0)               r125.5<1>:ud  r2.4<0;1,0>:ud    5:w              
(W)     mov (1|M0)               r125.6<1>:d   0:w                              
(W)     mov (1|M0)               a0.0<1>:ud    r3.0<0;1,0>:d                   
(W)     mov (1|M0)               a0.1<1>:ud    r3.1<0;1,0>:d                   
(W)     mov (1|M0)               a0.2<1>:ud    r3.3<0;1,0>:d                   
(W)     mov (1|M0)               a0.3<1>:ud    r3.5<0;1,0>:d                   
(W)     mov (8|M0)               r100.0<1>:ud  0x3C003C00:ud                             
        mov (8|M0)               r101.0<1>:ud  r100.0<1;1,0>:ud                 {I@1}
        mov (8|M0)               r102.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r103.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r104.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r105.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r106.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r107.0<1>:ud  r100.0<1;1,0>:ud                
        mov (8|M0)               r4.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r5.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r6.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r7.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r8.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r9.0<1>:f     0.0:f                               {Compacted}
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r11.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r12.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r13.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r14.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r15.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r16.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r17.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r18.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r19.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r20.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r21.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r22.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r23.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r24.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r25.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r26.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r27.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r28.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r29.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r30.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r31.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r32.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r33.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r34.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r35.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r36.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r37.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r38.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r39.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r40.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
(W)     cmp (8|M0)    (eq)f0.0   null<1>:ud    r125.5<0;1,0>:ud  0:w              
(W&f0.0) jmpi                                L7352                                
// A pair a + 256*b times 257 leaves a and b in bytes 0 and 2.
// Insert these nibbles as FP16 mantissas at exponent 10, then subtract
// 1024 exactly to obtain the original integers in DPAS pair order.
(W) mov (1|M0) r127.0<1>:ud 0x000F000F:ud
(W) mov (1|M0) r127.1<1>:ud 0x64006400:ud
L1376:
(W)     and (1|M0)               r126.4<1>:d   r125.6<0;1,0>:d   7:w              
(W)     shr (1|M0)               r2.0<1>:ud    r125.6<0;1,0>:ud  3:w              
(W)     mul (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     1152:w               {Compacted,I@1}
(W)     add (1|M0)               r2.0<1>:d     r2.0<0;1,0>:d     r126.1<0;1,0>:d  {Compacted,I@1}
(W)     add (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     r126.0<0;1,0>:d  {Compacted,I@1}
(W)     shr (1|M0)               r2.2<1>:ud    r126.4<0;1,0>:ud  1:w               {I@5}
(W)     shl (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     8:w               {I@1}
(W)     add (1|M0)               r2.2<1>:d     r2.2<0;1,0>:d     128:w               {I@1}
(W)     and (1|M0)               r126.5<1>:d   r126.4<0;1,0>:d   1:w              
(W)     shl (1|M0)               r126.5<1>:d   r126.5<0;1,0>:d   2:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r125.6<0;1,0>:d   9:w              
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r125.7<0;1,0>:d  {I@1}
// Eight interleaved rows give a 128-byte header (d, dmin, packed
// scales/minima) followed by four 256-byte nibble panels.
// Header bytes 32 and 64 begin the scale and minimum words. For j < 4
// use their low six bits per byte. For j >= 4 their top two bits extend
// the low and high nibbles of the corresponding byte at offset 96.
// r2.2 is the byte offset to panel j/2. r126.5 selects the low or high nibble.
(W)     mov (1|M0) r121.0<1>:d r2.0<0;1,0>:d
(W)     mov (1|M0) r122.0<1>:d r2.1<0;1,0>:d
(W)     add (1|M0) r123.0<1>:d r2.0<0;1,0>:d r2.2<0;1,0>:d
(W)     add (1|M0) r124.0<1>:d r2.1<0;1,0>:d r2.2<0;1,0>:d
(W)     send.ugm (1|M0) r108 r121 null:0 a0.1 0x2240E500 {ExBSO,A@4,$4}
(W)     send.ugm (1|M0) r112 r122 null:0 a0.1 0x2240E500 {ExBSO,A@3,$5}
(W)     send.ugm (1|M0) r52 r123 null:0 a0.1 0x2280F500 {ExBSO,A@2,$6}
(W)     send.ugm (1|M0) r68 r124 null:0 a0.1 0x2280F500 {ExBSO,A@1,$7}
// Prefetch the first live activation tile before unpacking either panel.
// Its two consecutive FP16 halves stay in r84..99 until the first DPAS.
(W)     sync.allrd ($4,$5)
(W)     mov (1|M0) r121.0<1>:d r2.3<0;1,0>:d {I@1}
(W)     add (1|M0) r122.0<1>:d r2.3<0;1,0>:d 256:w
(W)     send.ugm (1|M0) r84 r121 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r92 r122 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     add (1|M0)               r126.6<1>:d   r126.4<0;1,0>:d   -4:w              
(W)     shl (1|M0)               r126.6<1>:d   r126.6<0;1,0>:d   3:w               {I@1}
(W)     add (1|M0)               r126.7<1>:d   r126.6<0;1,0>:d   6:w               {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r126.4<0;1,0>:d   3:w              
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r126.4<0;1,0>:ud  4:w              
(W)     sync.allrd                           null                            
(W)     sync.allwr ($4,$5,$6,$7)
(W&~f0.1) jmpi                               L2168                                
L2088:
        shr (8|M0)               r117.0<1>:ud  r109.0<1;1,0>:ud  r2.3<0;1,0>:d    {I@3}
        shr (8|M0)               r118.0<1>:ud  r110.0<1;1,0>:ud  r2.3<0;1,0>:d   
        and (8|M0)               r117.0<1>:ud  r117.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r118.0<1>:ud  r118.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 L2344                                
L2168:
        shr (8|M0)               r116.0<1>:ud  r111.0<1;1,0>:ud  r126.6<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r117.0<1>:ud  r116.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r118.0<1>:ud  r116.0<1;1,0>:ud  4:w              
        shr (8|M0)               r116.0<1>:ud  r109.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r117.0<1>:ud  r117.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r116.0<1>:ud  r110.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r118.0<1>:ud  r118.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
L2344:
        mov (8|M0)               r117.0<1>:f   r117.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r118.0<1>:f   r118.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r116.0<1>:f   r108.0<1;1,0>:hf                
        mul (8|M0)               r117.0<1>:f   r117.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r116.0<1>:f   -r108.8<1;1,0>:hf               
        mul (8|M0)               r118.0<1>:f   r118.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r116.0<1>:ud  r59.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@1}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r66.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r66.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r67.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r67.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r58.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r64.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r64.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r65.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r65.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r57.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r62.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r62.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r63.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r63.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r56.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r60.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r60.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r61.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r61.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r55.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r58.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r58.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r59.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r59.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r54.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r56.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r56.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r57.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r57.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r53.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r54.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r54.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r55.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r55.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r52.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r52.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r52.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r53.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r53.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r126.4<0;1,0>:ud  4:w              
(W&~f0.1) jmpi                               L3928                                
L3848:
        shr (8|M0)               r119.0<1>:ud  r113.0<1;1,0>:ud  r2.3<0;1,0>:d   
        shr (8|M0)               r120.0<1>:ud  r114.0<1;1,0>:ud  r2.3<0;1,0>:d   
        and (8|M0)               r119.0<1>:ud  r119.0<1;1,0>:ud  63:w               {I@2}
        and (8|M0)               r120.0<1>:ud  r120.0<1;1,0>:ud  63:w               {I@2}
(W)     jmpi                                 L4104                                
L3928:
        shr (8|M0)               r116.0<1>:ud  r115.0<1;1,0>:ud  r126.6<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  255:w               {I@1}
        and (8|M0)               r119.0<1>:ud  r116.0<1;1,0>:ud  15:w               {I@1}
        shr (8|M0)               r120.0<1>:ud  r116.0<1;1,0>:ud  4:w              
        shr (8|M0)               r116.0<1>:ud  r113.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r119.0<1>:ud  r119.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
        shr (8|M0)               r116.0<1>:ud  r114.0<1;1,0>:ud  r126.7<0;1,0>:d 
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  3:w               {I@1}
        shl (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  4:w               {I@1}
        or (8|M0)                r120.0<1>:ud  r120.0<1;1,0>:ud  r116.0<1;1,0>:ud {Compacted,I@1}
L4104:
        mov (8|M0)               r119.0<1>:f   r119.0<1;1,0>:ud                 {Compacted,I@5}
        mov (8|M0)               r120.0<1>:f   r120.0<1;1,0>:ud                 {Compacted,I@1}
        mov (8|M0)               r116.0<1>:f   r112.0<1;1,0>:hf                
        mul (8|M0)               r119.0<1>:f   r119.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        mov (8|M0)               r116.0<1>:f   -r112.8<1;1,0>:hf               
        mul (8|M0)               r120.0<1>:f   r120.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
        shr (8|M0)               r116.0<1>:ud  r75.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@1}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r82.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r82.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r83.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r83.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r74.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r80.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r80.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r81.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r81.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r73.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r78.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r78.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r79.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r79.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r72.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r76.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r76.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r77.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r77.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r71.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r74.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r74.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r75.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r75.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r70.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r72.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r72.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r73.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r73.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r69.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r70.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r70.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r71.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r71.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
        shr (8|M0)               r116.0<1>:ud  r68.0<1;1,0>:ud   r126.5<0;1,0>:d  {F@4}
        and (8|M0)               r116.0<1>:ud  r116.0<1;1,0>:ud  0xF0F0F0F:ud              {I@1}
        mul (8|M0) r121.0<1>:ud r116.0<2;1,0>:uw 257:uw {I@1}
        mul (8|M0) r122.0<1>:ud r116.1<2;1,0>:uw 257:uw
        bfn.0xF8 (8|M0) r123.0<1>:ud r121.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        bfn.0xF8 (8|M0) r124.0<1>:ud r122.0<1;0>:ud r127.0<0;0>:ud r127.1<0>:ud {I@2}
        add (8|M0) r68.0<1>:hf r123.0<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r68.8<1>:hf r123.8<1;1,0>:hf -1024.0:hf {I@2}
        add (8|M0) r69.0<1>:hf r124.0<1;1,0>:hf -1024.0:hf {I@1}
        add (8|M0) r69.8<1>:hf r124.8<1;1,0>:hf -1024.0:hf {I@1}
(W)     shl (1|M0)               r2.3<1>:d     r125.6<0;1,0>:d   9:w              
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r125.7<0;1,0>:d  {I@1}
(W)     sync.nop null {A@1}
(W)     sync.nop null {$1.dst}
        dpas.8x8 (8|M0) r108:f null:f r52:hf r84.0:hf {$0}
(W)     sync.nop null {$2.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
// Pair the two eight-column accumulators of each route in consecutive
// GRFs. The FP32 update order within each column stays unchanged.
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r6.0<1>:f     r6.0<1;0>:f       r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f     r10.0<1;0>:f       r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f     r12.0<1;0>:f       r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f     r14.0<1;0>:f       r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,A@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r5.0<1>:f    r5.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r7.0<1>:f    r7.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f    r9.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r4.0<1>:f     r4.0<1;0>:f       r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r6.0<1>:f     r6.0<1;0>:f       r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r8.0<1>:f     r8.0<1;0>:f       r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r10.0<1>:f     r10.0<1;0>:f       r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r12.0<1>:f     r12.0<1;0>:f       r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r14.0<1>:f     r14.0<1;0>:f       r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r16.0<1>:f    r16.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r18.0<1>:f    r18.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r5.0<1>:f    r5.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r7.0<1>:f    r7.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r9.0<1>:f    r9.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r11.0<1>:f    r11.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r13.0<1>:f    r13.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r15.0<1>:f    r15.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r17.0<1>:f    r17.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r19.0<1>:f    r19.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  1:w              
(W&~f0.1) jmpi                               L7304                                
L6168:
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0) r121.0<1>:d r2.3<0;1,0>:d {I@1}
(W)     add (1|M0) r122.0<1>:d r2.3<0;1,0>:d 256:w
(W)     send.ugm (1|M0) r84 r121 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r92 r122 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     sync.nop null {$1.dst}
        dpas.8x8 (8|M0) r108:f null:f r52:hf r84.0:hf {$0}
(W)     sync.nop null {$2.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r20.0<1>:f    r20.0<1;0>:f      r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r22.0<1>:f    r22.0<1;0>:f      r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r24.0<1>:f    r24.0<1;0>:f      r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r26.0<1>:f    r26.0<1;0>:f      r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r28.0<1>:f    r28.0<1;0>:f      r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r30.0<1>:f    r30.0<1;0>:f      r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r32.0<1>:f    r32.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r34.0<1>:f    r34.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r21.0<1>:f    r21.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r23.0<1>:f    r23.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r25.0<1>:f    r25.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r27.0<1>:f    r27.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r29.0<1>:f    r29.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r31.0<1>:f    r31.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r33.0<1>:f    r33.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r35.0<1>:f    r35.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r125.4<0;1,0>:ud  2:w              
(W&~f0.1) jmpi                               L7304                                
L6752:
(W)     add (1|M0)               r2.3<1>:d     r2.3<0;1,0>:d     r3.6<0;1,0>:d   
(W)     mov (1|M0) r121.0<1>:d r2.3<0;1,0>:d {I@1}
(W)     add (1|M0) r122.0<1>:d r2.3<0;1,0>:d 256:w
(W)     send.ugm (1|M0) r84 r121 null:0 a0.0 0x2280F500 {ExBSO,A@2,$1}
(W)     send.ugm (1|M0) r92 r122 null:0 a0.0 0x2280F500 {ExBSO,A@1,$2}
(W)     sync.nop null {$1.dst}
        dpas.8x8 (8|M0) r108:f null:f r52:hf r84.0:hf {$0}
(W)     sync.nop null {$2.dst}
        dpas.8x8 (8|M0)          r108:f        r108:f            r60:hf            r92.0:hf         {$0}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r117.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r117.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r117.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r117.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r117.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r117.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r117.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r117.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r68:hf            r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r76:hf            r92.0:hf         {$0}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r119.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r119.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r119.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r119.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r119.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r119.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r119.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r119.0<1;0>:f     r115.0<1>:f      {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
        dpas.8x8 (8|M0)          r108:f        null:f            r100:hf           r84.0:hf         {$0}
        dpas.8x8 (8|M0)          r108:f        r108:f            r100:hf           r92.0:hf         {$0}
        mad (8|M0)               r36.0<1>:f    r36.0<1;0>:f      r118.0<1;0>:f     r108.0<1>:f      {Compacted,$0.dst}
        mad (8|M0)               r38.0<1>:f    r38.0<1;0>:f      r118.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r40.0<1>:f    r40.0<1;0>:f      r118.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r42.0<1>:f    r42.0<1;0>:f      r118.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r44.0<1>:f    r44.0<1;0>:f      r118.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r46.0<1>:f    r46.0<1;0>:f      r118.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r48.0<1>:f    r48.0<1;0>:f      r118.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r50.0<1>:f    r50.0<1;0>:f      r118.0<1;0>:f     r115.0<1>:f      {Compacted}
        mad (8|M0)               r37.0<1>:f    r37.0<1;0>:f      r120.0<1;0>:f     r108.0<1>:f      {Compacted}
        mad (8|M0)               r39.0<1>:f    r39.0<1;0>:f      r120.0<1;0>:f     r109.0<1>:f      {Compacted}
        mad (8|M0)               r41.0<1>:f    r41.0<1;0>:f      r120.0<1;0>:f     r110.0<1>:f      {Compacted}
        mad (8|M0)               r43.0<1>:f    r43.0<1;0>:f      r120.0<1;0>:f     r111.0<1>:f      {Compacted}
        mad (8|M0)               r45.0<1>:f    r45.0<1;0>:f      r120.0<1;0>:f     r112.0<1>:f      {Compacted}
        mad (8|M0)               r47.0<1>:f    r47.0<1;0>:f      r120.0<1;0>:f     r113.0<1>:f      {Compacted}
        mad (8|M0)               r49.0<1>:f    r49.0<1;0>:f      r120.0<1;0>:f     r114.0<1>:f      {Compacted}
        mad (8|M0)               r51.0<1>:f    r51.0<1;0>:f      r120.0<1;0>:f     r115.0<1>:f      {Compacted}
L7304:
(W)     add (1|M0)               r125.6<1>:d   r125.6<0;1,0>:d   1:w              
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r125.6<0;1,0>:ud  r125.5<0;1,0>:ud {I@1}
(W&f0.0) jmpi                                L1376                                
L7352:
// Each tile has room for eight route IDs, including the partial final tile.
// A32 byte offset = (route * output width + first column) * 4.
// r126.6:uw and r126.7:uw are the low and high halves of that row stride.
(W)     sync.allrd null
(W)     sync.allwr null
(W)     sync.nop null {A@1}
(W)     shl (1|M0) r2.2<1>:d r125.2<0;1,0>:d 2:w
(W)     add (1|M0) r2.0<1>:d r125.3<0;1,0>:d -r125.1<0;1,0>:d
(W)     add (1|M0) r121.0<1>:d r126.2<0;1,0>:d 0:w
(W)     send.ugm (1|M0) r122 r121 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r60.0<1>:d r122.0<1;1,0>:d r126.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r61.0<1>:d r122.0<1;1,0>:d r126.7<0;1,0>:uw
(W)     shl (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {I@1}
(W)     add (8|M0) r60.0<1>:d r60.0<1;1,0>:d r2.2<0;1,0>:d {I@3}
(W)     add (8|M0) r62.0<1>:d r60.0<1;1,0>:d r61.0<1;1,0>:d {I@1}
(W)     sync.nop null {I@1}
(W)     mov (1|M0) r52.0<1>:ud r62.0<0;1,0>:ud
(W)     mov (1|M0) r53.0<1>:ud r62.1<0;1,0>:ud
(W)     mov (1|M0) r54.0<1>:ud r62.2<0;1,0>:ud
(W)     mov (1|M0) r55.0<1>:ud r62.3<0;1,0>:ud
(W)     mov (1|M0) r56.0<1>:ud r62.4<0;1,0>:ud
(W)     mov (1|M0) r57.0<1>:ud r62.5<0;1,0>:ud
(W)     mov (1|M0) r58.0<1>:ud r62.6<0;1,0>:ud
(W)     mov (1|M0) r59.0<1>:ud r62.7<0;1,0>:ud
(W)     sync.nop null {I@1}
(W)     send.ugm (1|M0) null r52 r4:2 a0.3 0x2200C704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 1:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r53 r6:2 a0.3 0x2200C704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 2:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r54 r8:2 a0.3 0x2200C704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 3:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r55 r10:2 a0.3 0x2200C704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 4:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r56 r12:2 a0.3 0x2200C704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 5:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r57 r14:2 a0.3 0x2200C704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 6:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r58 r16:2 a0.3 0x2200C704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 7:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r59 r18:2 a0.3 0x2200C704 {ExBSO,$8}
(W)     sync.allrd null
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 8:w
(W&~f1.0) jmpi LstoresDone
LstoreTile1:
(W)     add (1|M0) r121.0<1>:d r126.2<0;1,0>:d 32:w
(W)     send.ugm (1|M0) r122 r121 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r60.0<1>:d r122.0<1;1,0>:d r126.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r61.0<1>:d r122.0<1;1,0>:d r126.7<0;1,0>:uw
(W)     shl (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {I@1}
(W)     add (8|M0) r60.0<1>:d r60.0<1;1,0>:d r2.2<0;1,0>:d {I@3}
(W)     add (8|M0) r62.0<1>:d r60.0<1;1,0>:d r61.0<1;1,0>:d {I@1}
(W)     sync.nop null {I@1}
(W)     mov (1|M0) r52.0<1>:ud r62.0<0;1,0>:ud
(W)     mov (1|M0) r53.0<1>:ud r62.1<0;1,0>:ud
(W)     mov (1|M0) r54.0<1>:ud r62.2<0;1,0>:ud
(W)     mov (1|M0) r55.0<1>:ud r62.3<0;1,0>:ud
(W)     mov (1|M0) r56.0<1>:ud r62.4<0;1,0>:ud
(W)     mov (1|M0) r57.0<1>:ud r62.5<0;1,0>:ud
(W)     mov (1|M0) r58.0<1>:ud r62.6<0;1,0>:ud
(W)     mov (1|M0) r59.0<1>:ud r62.7<0;1,0>:ud
(W)     sync.nop null {I@1}
(W)     send.ugm (1|M0) null r52 r20:2 a0.3 0x2200C704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 9:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r53 r22:2 a0.3 0x2200C704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 10:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r54 r24:2 a0.3 0x2200C704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 11:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r55 r26:2 a0.3 0x2200C704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 12:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r56 r28:2 a0.3 0x2200C704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 13:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r57 r30:2 a0.3 0x2200C704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 14:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r58 r32:2 a0.3 0x2200C704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 15:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r59 r34:2 a0.3 0x2200C704 {ExBSO,$8}
(W)     sync.allrd null
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 16:w
(W&~f1.0) jmpi LstoresDone
LstoreTile2:
(W)     add (1|M0) r121.0<1>:d r126.2<0;1,0>:d 64:w
(W)     send.ugm (1|M0) r122 r121 null:0 a0.2 0x2210C500 {ExBSO,A@1,$0}
(W)     mul (8|M0) r60.0<1>:d r122.0<1;1,0>:d r126.6<0;1,0>:uw {$0.dst}
(W)     mul (8|M0) r61.0<1>:d r122.0<1;1,0>:d r126.7<0;1,0>:uw
(W)     shl (8|M0) r61.0<1>:d r61.0<1;1,0>:d 16:w {I@1}
(W)     add (8|M0) r60.0<1>:d r60.0<1;1,0>:d r2.2<0;1,0>:d {I@3}
(W)     add (8|M0) r62.0<1>:d r60.0<1;1,0>:d r61.0<1;1,0>:d {I@1}
(W)     sync.nop null {I@1}
(W)     mov (1|M0) r52.0<1>:ud r62.0<0;1,0>:ud
(W)     mov (1|M0) r53.0<1>:ud r62.1<0;1,0>:ud
(W)     mov (1|M0) r54.0<1>:ud r62.2<0;1,0>:ud
(W)     mov (1|M0) r55.0<1>:ud r62.3<0;1,0>:ud
(W)     mov (1|M0) r56.0<1>:ud r62.4<0;1,0>:ud
(W)     mov (1|M0) r57.0<1>:ud r62.5<0;1,0>:ud
(W)     mov (1|M0) r58.0<1>:ud r62.6<0;1,0>:ud
(W)     mov (1|M0) r59.0<1>:ud r62.7<0;1,0>:ud
(W)     sync.nop null {I@1}
(W)     send.ugm (1|M0) null r52 r36:2 a0.3 0x2200C704 {ExBSO,$1}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 17:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r53 r38:2 a0.3 0x2200C704 {ExBSO,$2}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 18:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r54 r40:2 a0.3 0x2200C704 {ExBSO,$3}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 19:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r55 r42:2 a0.3 0x2200C704 {ExBSO,$4}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 20:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r56 r44:2 a0.3 0x2200C704 {ExBSO,$5}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 21:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r57 r46:2 a0.3 0x2200C704 {ExBSO,$6}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 22:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r58 r48:2 a0.3 0x2200C704 {ExBSO,$7}
(W)     cmp (1|M0) (gt)f1.0 null<1>:ud r2.0<0;1,0>:ud 23:w
(W&~f1.0) jmpi LstoresDone
(W)     send.ugm (1|M0) null r59 r50:2 a0.3 0x2200C704 {ExBSO,$8}
LstoresDone:
(W)     sync.allrd null
(W)     sync.allwr null
L14800:
(W)     mov (8|M0)               r127.0<1>:f   r1.0<1;1,0>:f                    {Compacted}
(W)     sync.nop                             null                             {Compacted,F@1}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,$0} // wr:1+0, rd:0; end of thread
L14832:
