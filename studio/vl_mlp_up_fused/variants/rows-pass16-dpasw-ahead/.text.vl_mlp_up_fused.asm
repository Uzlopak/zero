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
(W)     mov (8|M0)               r105.0<1>:ud  r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Rows first inside passes of 16 row blocks: x counts blocks in a pass, y the channel chunks, z the passes. Grid {16, 34, passes}.
(W)     shl (1|M0)               r106.1<1>:d   r105.7<0;1,0>:d   4:w               {A@1}
(W)     add (1|M0)               r106.1<1>:d   r106.1<0;1,0>:d   r105.1<0;1,0>:d   {I@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
        shr (8|M0)               r6.0<1>:ud    r1.0<1;1,0>:uw    3:w               {$0.dst}
(W)     shl (1|M0)               r106.0<1>:d   r106.1<0;1,0>:d   6:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.0<1>:d     r105.6<0;1,0>:d   7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r105.8<0;1,0>:ub  3:w              
(W)     add (1|M0)               r5.6<1>:d     r5.0<0;1,0>:d     -1:w               {Compacted,$2.dst}
// Groups past the last row, or past the last channel chunk under another grid, leave before any other load or barrier.
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r106.0<0;1,0>:ud  r5.6<0;1,0>:ud   {I@1}
(W&f1.0) jmpi                                 L124576
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r105.6<0;1,0>:ud  0x21:uw           {I@1}
(W&f1.0) jmpi                                 L124576
        mov (8|M0)               r4.0<1>:d     r3.0<1;1,0>:w                    {I@6}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@5}
        add (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw    256:w              
        add3 (8|M0)              r107.0<1>:d   r2.0<0;0>:d       r2.1<0;0>:d       r4.0<1>:d        {I@3}
        sel (8|M0)    (lt)f0.0   r113.0<1>:ud  r6.0<1;1,0>:ud    r5.6<0;1,0>:ud   {Compacted,I@3}
        add (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw    128:w              
        add (8|M0)               r6.0<1>:d     r1.0<1;1,0>:uw    384:w              
        shl (8|M0)               r114.0<1>:d   r4.0<1;1,0>:d     2:w               {Compacted}
// Wait for all four row offsets before deriving the 16-row SLM stripes.
        sync.nop null {I@1}
        shr (8|M0)               r3.0<1>:ud    r2.0<1;1,0>:ud    3:w
        shr (8|M0)               r8.0<1>:ud    r6.0<1;1,0>:ud    3:w
        shr (8|M0)               r4.0<1>:ud    r7.0<1;1,0>:ud    3:w
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@3}
        or (8|M0)                r8.0<1>:d     r8.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@3}
        or (8|M0)                r4.0<1>:d     r4.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@3}
        shl (8|M0)               r112.0<1>:d   r1.0<1;1,0>:uw    2:w              
        mov (8|M0)               r97.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:ud   0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r103.0<1>:ud  0x0:ud                             
        mov (8|M0)               r104.0<1>:ud  0x0:ud                             
        mov (8|M0)               r89.0<1>:ud   0x0:ud                             
        mov (8|M0)               r90.0<1>:ud   0x0:ud                             
        mov (8|M0)               r91.0<1>:ud   0x0:ud                             
        mov (8|M0)               r92.0<1>:ud   0x0:ud                             
        mov (8|M0)               r93.0<1>:ud   0x0:ud                             
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r81.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r82.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r83.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r84.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r85.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r86.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r73.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r74.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r75.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r76.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r77.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r78.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r79.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r80.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r65.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r66.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r67.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r68.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r69.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r70.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r71.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r72.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r57.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r58.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r59.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r60.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r61.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r62.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r63.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r64.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r49.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r50.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r51.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r52.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r53.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r54.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r55.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r56.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r41.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r42.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r43.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r44.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r45.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r46.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r47.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r48.0<1>:f    0.0:f                               {Compacted}
        shl (8|M0)               r108.0<1>:d   r7.0<1;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r116.0<1>:ud  r107.0<1;1,0>:ud  0x10CF:uw             
        shl (8|M0)               r110.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r119.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r111.0<1>:ud  r3.0<1;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r120.0<1>:ud  r8.0<1;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r109.0<1>:ud  r4.0<1;1,0>:ud    r5.6<0;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r5.6<1>:d     0:w                              
// Each SIMD8 subgroup stages four rows. Lane j reads word j (halves 2j and
// 2j+1). The clamped row indices are constant across the entire K loop.
        sync.allwr null
        sync.nop null {A@1}
        mad (8|M0) r113.0<1>:d r114.0<1;0>:d r113.0<1;0>:d 2304:w {A@1}
        mad (8|M0) r111.0<1>:d r114.0<1;0>:d r111.0<1;0>:d 2304:w
        mad (8|M0) r109.0<1>:d r114.0<1;0>:d r109.0<1;0>:d 2304:w
        mad (8|M0) r120.0<1>:d r114.0<1;0>:d r120.0<1;0>:d 2304:w
        mul (8|M0) r115.0<1>:d r116.0<1;1,0>:d 2304:w
(W)     mov (2|M0) a0.0<1>:ud r5.2<1;1,0>:ud
// dpasw: threads 2n and 2n + 1 share each tile. The even one loads rows 0-3, the odd one rows 4-7, 128 bytes further.
(W)     and (1|M0) r1.0<1>:ud r105.8<0;1,0>:ub 1:uw
(W)     shl (1|M0) r1.0<1>:ud r1.0<0;1,0>:ud 7:w {I@1}
(W)     add (1|M0) r121.0<1>:ud r1.0<0;1,0>:ud 256:uw {I@1}
(W)     add (1|M0) r122.0<1>:ud r1.0<0;1,0>:ud 512:uw {I@2}
(W)     add (1|M0) r123.0<1>:ud r1.0<0;1,0>:ud 768:uw {I@3}
(W)     add (1|M0) r124.0<1>:ud r1.0<0;1,0>:ud 1024:uw {I@4}
(W)     add (1|M0) r125.0<1>:ud r1.0<0;1,0>:ud 1280:uw {I@5}
(W)     add (1|M0) r126.0<1>:ud r1.0<0;1,0>:ud 1536:uw {I@6}
(W)     add (1|M0) r127.0<1>:ud r1.0<0;1,0>:ud 1792:uw {I@7}
// Loads run one block ahead, into the registers dpasw leaves free (r18-r21). Block 0 is asked for here.
        send.ugm (8|M0) r18 r113 null:0 a0.0 0x22100500 {ExBSO,$0}
        send.ugm (8|M0) r19 r111 null:0 a0.0 0x22100500 {ExBSO,$1}
        send.ugm (8|M0) r20 r109 null:0 a0.0 0x22100500 {ExBSO,$2}
        send.ugm (8|M0) r21 r120 null:0 a0.0 0x22100500 {ExBSO,$3}
        send.ugm (8|M0) r6 r115 null:0 a0.1 0x22804500 {ExBSO,$4}
        add (8|M0) r113.0<1>:d r113.0<1;1,0>:d 32:w {$0.src}
        add (8|M0) r111.0<1>:d r111.0<1;1,0>:d 32:w {$1.src}
        add (8|M0) r109.0<1>:d r109.0<1;1,0>:d 32:w {$2.src}
        add (8|M0) r120.0<1>:d r120.0<1;1,0>:d 32:w {$3.src}
        add (8|M0) r115.0<1>:d r115.0<1;1,0>:d 32:w {$4.src}
L1352:
// f0.0: there is a next block to ask for. The last one must not read past the buffers.
// A@1: the counter and the pointers were written just before the jump or the label.
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.6<0;1,0>:ud  0x47:uw   {A@1}
        sync.allwr ($0,$1,$2,$3)
        send.slm (8|M0) null r112 r18:1 0x0 0x02000504 {$0}
        send.slm (8|M0) null r110 r19:1 0x0 0x02000504 {$1}
        send.slm (8|M0) null r108 r20:1 0x0 0x02000504 {$2}
        send.slm (8|M0) null r119 r21:1 0x0 0x02000504 {$3}
        sync.allrd ($0,$1,$2,$3)
// The next block's activations travel while this block is multiplied.
(f0.0)  send.ugm (8|M0) r18 r113 null:0 a0.0 0x22100500 {ExBSO,$0}
(f0.0)  send.ugm (8|M0) r19 r111 null:0 a0.0 0x22100500 {ExBSO,$1}
(f0.0)  send.ugm (8|M0) r20 r109 null:0 a0.0 0x22100500 {ExBSO,$2}
(f0.0)  send.ugm (8|M0) r21 r120 null:0 a0.0 0x22100500 {ExBSO,$3}
        add (8|M0) r113.0<1>:d r113.0<1;1,0>:d 32:w {$0.src}
        add (8|M0) r111.0<1>:d r111.0<1;1,0>:d 32:w {$1.src}
        add (8|M0) r109.0<1>:d r109.0<1;1,0>:d 32:w {$2.src}
        add (8|M0) r120.0<1>:d r120.0<1;1,0>:d 32:w {$3.src}
(W)     send.slm (1|M0) r2 r105 null:0 0x0 0x0210001F {$5}
(W)     mov (1|M0) r3.2<1>:f 0.0:f
(W)     mov (2|M0) r3.10<1>:ub r105.11<0;1,0>:ub {F@1}
(W)     mov (8|M0) null<1>:ud r2.0<1;1,0>:ud {$5.dst}
(W)     send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@2,$6}
(W)     sync.bar null
// Eight words per row keep the eight native lanes on consecutive banks.
// Rotate three 8-GRF activation tiles while reusing the same weight tile.
        sync.allrd ($6)
// Each thread loads its four rows of a tile (128 bytes); dpasw takes the other four from the neighbour.
(W)     send.slm (1|M0) r14 r1 null:0 0x0 0x0240E500 {A@1,$7} // load.slm.d32x32t.a32
(W)     send.slm (1|M0) r22 r121 null:0 0x0 0x0240E500 {A@1,$8} // load.slm.d32x32t.a32
(W)     send.slm (1|M0) r30 r122 null:0 0x0 0x0240E500 {A@1,$9} // load.slm.d32x32t.a32
        sync.nop null {$4.dst}
        sync.allwr ($7)
        dpasw.8x8 (8|M0) r41:f r41:f r6:hf r14.0:hf {$10}
        sync.nop null {$10.src}
(W)     send.slm (1|M0) r14 r123 null:0 0x0 0x0240E500 {A@1,$7} // load.slm.d32x32t.a32
        sync.allwr ($8)
        dpasw.8x8 (8|M0) r49:f r49:f r6:hf r22.0:hf {$11}
        sync.nop null {$11.src}
(W)     send.slm (1|M0) r22 r124 null:0 0x0 0x0240E500 {A@1,$8} // load.slm.d32x32t.a32
        sync.allwr ($9)
        dpasw.8x8 (8|M0) r57:f r57:f r6:hf r30.0:hf {$12}
        sync.nop null {$12.src}
(W)     send.slm (1|M0) r30 r125 null:0 0x0 0x0240E500 {A@1,$9} // load.slm.d32x32t.a32
        sync.allwr ($7)
        dpasw.8x8 (8|M0) r65:f r65:f r6:hf r14.0:hf {$10}
        sync.nop null {$10.src}
(W)     send.slm (1|M0) r14 r126 null:0 0x0 0x0240E500 {A@1,$7} // load.slm.d32x32t.a32
        sync.allwr ($8)
        dpasw.8x8 (8|M0) r73:f r73:f r6:hf r22.0:hf {$11}
        sync.nop null {$11.src}
(W)     send.slm (1|M0) r22 r127 null:0 0x0 0x0240E500 {A@1,$8} // load.slm.d32x32t.a32
        sync.allwr ($9)
        dpasw.8x8 (8|M0) r81:f r81:f r6:hf r30.0:hf {$12}
        sync.allwr ($7)
        dpasw.8x8 (8|M0) r89:f r89:f r6:hf r14.0:hf {$10}
        sync.allwr ($8)
        dpasw.8x8 (8|M0) r97:f r97:f r6:hf r22.0:hf {$11}
// Wait for the multiplies only: the next block's loads stay under way.
        sync.allwr ($7,$8,$9,$10,$11,$12)
        sync.allrd ($7,$8,$9,$10,$11,$12)
(f0.0)  send.ugm (8|M0) r6 r115 null:0 a0.1 0x22804500 {ExBSO,$4}
        add (8|M0) r115.0<1>:d r115.0<1;1,0>:d 32:w {$4.src}
(W)     send.slm (1|M0)          r14      r105    null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r2.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r2.10<1>:ub   r105.11<0;1,0>:ub                {F@1}
(W)     mov (8|M0)               null<1>:ud    r14.0<1;1,0>:ud                  {$13.dst}
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.allrd null
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.6<0;1,0>:ud    0x47:uw             
(~f1.1) goto (8|M0)                          L4216                  L4216                
L4184:
(W)     add (1|M0)               r5.6<1>:d     r5.6<0;1,0>:d     1:w              
(W)     jmpi                                 L1352                                
L4216:
        join (8|M0)                          L4232                                
L4232:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
        shl (8|M0)               r2.0<1>:d     r107.0<1;1,0>:d   1:w               {Compacted,$9.src}
        shl (8|M0)               r118.0<1>:d   r116.0<1;1,0>:d   2:w               {Compacted}
(W)     mov (1|M0)               r16.3<1>:ud   0x3F000000:ud                             
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.0<0;1,0>:ud  r5.0<0;1,0>:ud  
(W)     mov (1|M0)               r16.2<1>:ud   0x3E2AAAAA:ud                             
(W)     mov (1|M0)               r16.1<1>:ud   0x3D2AA9C1:ud                             
(W)     mov (1|M0)               r16.0<1>:f    8.333452e-03:f                              
(W)     mov (1|M0)               r106.7<1>:f   0x39506967:f                              
(W)     mov (1|M0)               r106.6<1>:f   0x3AB743CE:f                              
(W)     mov (1|M0)               r106.5<1>:f   0xB5BFBE8E:f                              
(W)     mov (1|M0)               r106.4<1>:f   0xBF317200:f                              
(W)     mov (1|M0)               r106.3<1>:f   1.442695e+00:f                              
(W)     mov (1|M0)               r106.2<1>:f   0x3E2AAAAB:f                              
(W)     mov (1|M0)               r16.5<1>:f    0.044715:f                              
(W)     mov (1|M0)               r16.4<1>:f    1.0:f                               {Compacted}
        add (8|M0)               r117.0<1>:d   r5.1<0;1,0>:d     r2.0<1;1,0>:d    {Compacted,I@6}
(~f1.1) goto (8|M0)                          L6304                  L6304                
L4488:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,A@3,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$8)                
        sync.allrd                           ($12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r41.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r21.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r126.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r126.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L4672                  L4672                
L4640:
        mov (8|M0)               r126.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L4672                  L6168                
L4672:
        join (8|M0)                          L6168                                
L4688:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r126.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L6168                  L6168                
L4720:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r126.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L5408                  L5408                
L4752:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r126.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L4848                  L4848                
L4784:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r126.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r126.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L4848                  L6168                
L4848:
        join (8|M0)                          L5408                                
L4864:
        mul (8|M0)               acc0.0<1>:f   r126.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r126.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L5408                  L6168                
L5408:
        join (8|M0)                          L6168                                
L5424:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r126.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r126.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r126.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r126.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r126.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$0}
        add (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$2.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r126.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L6168:
        join (8|M0)                          L6304                                
L6184:
        add (8|M0)               r2.0<1>:f     r126.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mul (1|M0)               acc0.0<1>:d   r106.1<0;1,0>:d   0x6800:uw             
        mul (8|M0)               r2.0<1>:f     r21.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mach (1|M0)              r3.0<1>:d     r106.1<0;1,0>:d   550912:d              
        mov (8|M0)               r6.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        add (8|M0)               r4.0<1>:d     r117.0<1;1,0>:d   r3.0<0;1,0>:d    {Compacted,I@1}
        mov (8|M0)               r7.0<1>:ud    r6.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r4      r7:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L6304:
        join (8|M0)                          L6320                                
L6320:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   1:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8192                  L8192                
L6376:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$8)                
        sync.allrd                           ($12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r42.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r20.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r125.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r125.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L6568                  L6568                
L6536:
        mov (8|M0)               r125.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L6568                  L8072                
L6568:
        join (8|M0)                          L8072                                
L6584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r125.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L8072                  L8072                
L6616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r125.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L7312                  L7312                
L6648:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r125.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L6744                  L6744                
L6680:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r125.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r125.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L6744                  L8072                
L6744:
        join (8|M0)                          L7312                                
L6760:
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r125.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L7312                  L8072                
L7312:
        join (8|M0)                          L8072                                
L7328:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r125.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r125.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r125.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r125.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r125.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$15}
        add (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$2.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L8072:
        join (8|M0)                          L8192                                
L8088:
        add (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r20.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L8192:
        join (8|M0)                          L8208                                
L8208:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   2:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10072                  L10072                
L8264:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$8)                
        sync.allrd                           ($1,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r43.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r19.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r124.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r124.0<1;1,0>:f   r124.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L8456                  L8456                
L8424:
        mov (8|M0)               r124.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L8456                  L9952                
L8456:
        join (8|M0)                          L9952                                
L8472:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r124.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L9952                  L9952                
L8504:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r124.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L9192                  L9192                
L8536:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r124.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L8632                  L8632                
L8568:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r124.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r124.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L8632                  L9952                
L8632:
        join (8|M0)                          L9192                                
L8648:
        mul (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r124.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L9192                  L9952                
L9192:
        join (8|M0)                          L9952                                
L9208:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r124.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   r124.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r124.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r124.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r124.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r124.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$9}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$15.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r124.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L9952:
        join (8|M0)                          L10072                                
L9968:
        add (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L10072:
        join (8|M0)                          L10088                                
L10088:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   3:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11960                  L11960                
L10144:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$8)                
        sync.allrd                           ($1,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r44.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r123.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r123.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L10336                  L10336                
L10304:
        mov (8|M0)               r123.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L10336                  L11840                
L10336:
        join (8|M0)                          L11840                                
L10352:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r123.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L11840                  L11840                
L10384:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r123.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L11080                  L11080                
L10416:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r123.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L10512                  L10512                
L10448:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r123.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r123.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L10512                  L11840                
L10512:
        join (8|M0)                          L11080                                
L10528:
        mul (8|M0)               acc0.0<1>:f   r123.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r123.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L11080                  L11840                
L11080:
        join (8|M0)                          L11840                                
L11096:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r123.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r123.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r123.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r123.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r123.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$9}
        add (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r123.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L11840:
        join (8|M0)                          L11960                                
L11856:
        add (8|M0)               acc0.0<1>:f   r123.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r18.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L11960:
        join (8|M0)                          L11976                                
L11976:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   4:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13840                  L13840                
L12032:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($8,$9)                
        sync.allrd                           ($1,$2,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r45.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r17.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r122.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r122.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L12224                  L12224                
L12192:
        mov (8|M0)               r122.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L12224                  L13720                
L12224:
        join (8|M0)                          L13720                                
L12240:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r122.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L13720                  L13720                
L12272:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r122.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L12960                  L12960                
L12304:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r122.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L12400                  L12400                
L12336:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r122.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r122.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L12400                  L13720                
L12400:
        join (8|M0)                          L12960                                
L12416:
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r122.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L12960                  L13720                
L12960:
        join (8|M0)                          L13720                                
L12976:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r122.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r122.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r122.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r122.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r122.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r122.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$9}
        add (8|M0)               acc1.0<1>:f   r122.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$11}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$12}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L13720:
        join (8|M0)                          L13840                                
L13736:
        add (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r17.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L13840:
        join (8|M0)                          L13856                                
L13856:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   5:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L15720                  L15720                
L13912:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($1,$2,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r46.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        sync.nop                             null                             {Compacted,$0.src}
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$4.src}
        mul (8|M0)               r127.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r121.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r121.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L14096                  L14096                
L14064:
        mov (8|M0)               r121.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L14096                  L15600                
L14096:
        join (8|M0)                          L15600                                
L14112:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r121.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L15600                  L15600                
L14144:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r121.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L14840                  L14840                
L14176:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r121.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L14272                  L14272                
L14208:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r121.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r121.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L14272                  L15600                
L14272:
        join (8|M0)                          L14840                                
L14288:
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$13}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r121.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L14840                  L15600                
L14840:
        join (8|M0)                          L15600                                
L14856:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r121.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r121.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r121.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r121.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r121.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$14}
        add (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$6}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$10}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$7.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$10.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r121.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L15600:
        join (8|M0)                          L15720                                
L15616:
        add (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r127.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L15720:
        join (8|M0)                          L15736                                
L15736:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   6:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L17592                  L17592                
L15792:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$8)                
        sync.allrd                           ($1,$2,$4,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r47.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r126.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r120.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r120.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L15976                  L15976                
L15944:
        mov (8|M0)               r120.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L15976                  L17472                
L15976:
        join (8|M0)                          L17472                                
L15992:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r120.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L17472                  L17472                
L16024:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r120.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L16712                  L16712                
L16056:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r120.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L16152                  L16152                
L16088:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r120.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r120.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L16152                  L17472                
L16152:
        join (8|M0)                          L16712                                
L16168:
        mul (8|M0)               acc0.0<1>:f   r120.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$1}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r120.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L16712                  L17472                
L16712:
        join (8|M0)                          L17472                                
L16728:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r120.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r120.0<1;1,0>:f   r120.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r120.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r120.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r120.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r120.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r120.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$11}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r120.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L17472:
        join (8|M0)                          L17592                                
L17488:
        add (8|M0)               acc0.0<1>:f   r120.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r126.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L17592:
        join (8|M0)                          L17608                                
L17608:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   7:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L19472                  L19472                
L17664:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$8)                
        sync.allrd                           ($1,$2,$4,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r48.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r125.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r119.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r119.0<1;1,0>:f   r119.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L17848                  L17848                
L17816:
        mov (8|M0)               r119.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L17848                  L19352                
L17848:
        join (8|M0)                          L19352                                
L17864:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r119.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L19352                  L19352                
L17896:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r119.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L18592                  L18592                
L17928:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r119.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L18024                  L18024                
L17960:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r119.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r119.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L18024                  L19352                
L18024:
        join (8|M0)                          L18592                                
L18040:
        mul (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$14}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$6}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r119.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L18592                  L19352                
L18592:
        join (8|M0)                          L19352                                
L18608:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r119.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r119.0<1;1,0>:f   r119.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r119.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r119.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r119.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r119.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$7}
        add (8|M0)               acc1.0<1>:f   r119.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$10}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$4}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$3.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$4.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$0}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r119.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L19352:
        join (8|M0)                          L19472                                
L19368:
        add (8|M0)               acc0.0<1>:f   r119.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r125.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L19472:
        join (8|M0)                          L19488                                
L19488:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   8:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L21344                  L21344                
L19544:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$15)                
        sync.allrd                           ($1,$2,$4,$9,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r49.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r124.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r116.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r116.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L19728                  L19728                
L19696:
        mov (8|M0)               r116.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L19728                  L21224                
L19728:
        join (8|M0)                          L21224                                
L19744:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r116.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L21224                  L21224                
L19776:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r116.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L20464                  L20464                
L19808:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r116.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L19904                  L19904                
L19840:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r116.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r116.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L19904                  L21224                
L19904:
        join (8|M0)                          L20464                                
L19920:
        mul (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r116.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L20464                  L21224                
L20464:
        join (8|M0)                          L21224                                
L20480:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r116.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r116.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r116.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r116.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r116.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r116.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$12}
        add (8|M0)               acc1.0<1>:f   r116.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$9}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$13}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$8.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r116.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L21224:
        join (8|M0)                          L21344                                
L21240:
        add (8|M0)               acc0.0<1>:f   r116.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r124.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L21344:
        join (8|M0)                          L21360                                
L21360:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   9:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L23224                  L23224                
L21416:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$6)                
        sync.allrd                           ($1,$2,$4,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r123.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r115.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r115.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L21600                  L21600                
L21568:
        mov (8|M0)               r115.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L21600                  L23104                
L21600:
        join (8|M0)                          L23104                                
L21616:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r115.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L23104                  L23104                
L21648:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r115.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L22344                  L22344                
L21680:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r115.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L21776                  L21776                
L21712:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r115.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r115.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L21776                  L23104                
L21776:
        join (8|M0)                          L22344                                
L21792:
        mul (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$7}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r115.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L22344                  L23104                
L22344:
        join (8|M0)                          L23104                                
L22360:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r115.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r115.0<1;1,0>:f   r115.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r115.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r115.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r115.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r115.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$3}
        add (8|M0)               acc1.0<1>:f   r115.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$4}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$1}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r115.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L23104:
        join (8|M0)                          L23224                                
L23120:
        add (8|M0)               acc0.0<1>:f   r115.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r123.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L23224:
        join (8|M0)                          L23240                                
L23240:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   10:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L25088                  L25088                
L23296:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($1,$2,$4,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r51.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r122.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r114.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r114.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L23472                  L23472                
L23440:
        mov (8|M0)               r114.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L23472                  L24968                
L23472:
        join (8|M0)                          L24968                                
L23488:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r114.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L24968                  L24968                
L23520:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r114.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L24208                  L24208                
L23552:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r114.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L23648                  L23648                
L23584:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r114.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r114.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L23648                  L24968                
L23648:
        join (8|M0)                          L24208                                
L23664:
        mul (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$12}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r114.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L24208                  L24968                
L24208:
        join (8|M0)                          L24968                                
L24224:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r114.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r114.0<1;1,0>:f   r114.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r114.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r114.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r114.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r114.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$8}
        add (8|M0)               acc1.0<1>:f   r114.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$13}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$14}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r114.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L24968:
        join (8|M0)                          L25088                                
L24984:
        add (8|M0)               acc0.0<1>:f   r114.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r122.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L25088:
        join (8|M0)                          L25104                                
L25104:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   11:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L26968                  L26968                
L25160:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$10)                
        sync.allrd                           ($1,$2,$4,$7,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r52.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r121.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r113.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r113.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L25344                  L25344                
L25312:
        mov (8|M0)               r113.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L25344                  L26848                
L25344:
        join (8|M0)                          L26848                                
L25360:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r113.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L26848                  L26848                
L25392:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r113.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L26088                  L26088                
L25424:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r113.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L25520                  L25520                
L25456:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r113.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r113.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L25520                  L26848                
L25520:
        join (8|M0)                          L26088                                
L25536:
        mul (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$4}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r113.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L26088                  L26848                
L26088:
        join (8|M0)                          L26848                                
L26104:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r113.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r113.0<1;1,0>:f   r113.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r113.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r113.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r113.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r113.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$0}
        add (8|M0)               acc1.0<1>:f   r113.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$15.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r113.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L26848:
        join (8|M0)                          L26968                                
L26864:
        add (8|M0)               acc0.0<1>:f   r113.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r121.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L26968:
        join (8|M0)                          L26984                                
L26984:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   12:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L28840                  L28840                
L27040:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$9)                
        sync.allrd                           ($1,$2,$4,$7,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r53.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r120.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r112.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r112.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L27224                  L27224                
L27192:
        mov (8|M0)               r112.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L27224                  L28720                
L27224:
        join (8|M0)                          L28720                                
L27240:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r112.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L28720                  L28720                
L27272:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r112.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L27960                  L27960                
L27304:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r112.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L27400                  L27400                
L27336:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r112.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r112.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L27400                  L28720                
L27400:
        join (8|M0)                          L27960                                
L27416:
        mul (8|M0)               acc0.0<1>:f   r112.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$8}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$13}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r112.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L27960                  L28720                
L27960:
        join (8|M0)                          L28720                                
L27976:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r112.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r112.0<1;1,0>:f   r112.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r112.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r112.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r112.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r112.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$5}
        add (8|M0)               acc1.0<1>:f   r112.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$14}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$7}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$6.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r112.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L28720:
        join (8|M0)                          L28840                                
L28736:
        add (8|M0)               acc0.0<1>:f   r112.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r120.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L28840:
        join (8|M0)                          L28856                                
L28856:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   13:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L30720                  L30720                
L28912:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$5)                
        sync.allrd                           ($1,$2,$3,$7,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r54.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r119.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r111.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r111.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L29096                  L29096                
L29064:
        mov (8|M0)               r111.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L29096                  L30600                
L29096:
        join (8|M0)                          L30600                                
L29112:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r111.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L30600                  L30600                
L29144:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r111.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L29840                  L29840                
L29176:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r111.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L29272                  L29272                
L29208:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r111.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r111.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L29272                  L30600                
L29272:
        join (8|M0)                          L29840                                
L29288:
        mul (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$0}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r111.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L29840                  L30600                
L29840:
        join (8|M0)                          L30600                                
L29856:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r111.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   r111.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r111.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r111.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r111.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r111.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$15}
        add (8|M0)               acc1.0<1>:f   r111.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$12}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$11.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r111.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L30600:
        join (8|M0)                          L30720                                
L30616:
        add (8|M0)               acc0.0<1>:f   r111.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r119.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L30720:
        join (8|M0)                          L30736                                
L30736:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   14:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L32592                  L32592                
L30792:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$13)                
        sync.allrd                           ($1,$2,$3,$4,$7,$8,$9,$12,$14,$15)                
        add (8|M0)               r3.0<1>:f     r55.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f       {$0.src}
        mul (8|M0)               r116.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r110.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r110.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L30976                  L30976                
L30944:
        mov (8|M0)               r110.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L30976                  L32472                
L30976:
        join (8|M0)                          L32472                                
L30992:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r110.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L32472                  L32472                
L31024:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r110.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L31712                  L31712                
L31056:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r110.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L31152                  L31152                
L31088:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r110.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r110.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L31152                  L32472                
L31152:
        join (8|M0)                          L31712                                
L31168:
        mul (8|M0)               acc0.0<1>:f   r110.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$5}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$14}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r110.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L31712                  L32472                
L31712:
        join (8|M0)                          L32472                                
L31728:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r110.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r110.0<1;1,0>:f   r110.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r110.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r110.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r110.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r110.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$6}
        add (8|M0)               acc1.0<1>:f   r110.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$7}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$3}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$10.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$3.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r110.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L32472:
        join (8|M0)                          L32592                                
L32488:
        add (8|M0)               acc0.0<1>:f   r110.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r116.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L32592:
        join (8|M0)                          L32608                                
L32608:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   15:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L34472                  L34472                
L32664:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$5)                
        sync.allrd                           ($0,$2,$3,$4,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r56.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r115.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r109.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r109.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L32848                  L32848                
L32816:
        mov (8|M0)               r109.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L32848                  L34352                
L32848:
        join (8|M0)                          L34352                                
L32864:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r109.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L34352                  L34352                
L32896:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r109.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L33592                  L33592                
L32928:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r109.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L33024                  L33024                
L32960:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r109.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r109.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L33024                  L34352                
L33024:
        join (8|M0)                          L33592                                
L33040:
        mul (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$15}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r109.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L33592                  L34352                
L33592:
        join (8|M0)                          L34352                                
L33608:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r109.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   r109.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r109.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r109.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r109.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r109.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$11}
        add (8|M0)               acc1.0<1>:f   r109.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$12}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$8}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$8.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$13}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r109.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L34352:
        join (8|M0)                          L34472                                
L34368:
        add (8|M0)               acc0.0<1>:f   r109.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r115.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L34472:
        join (8|M0)                          L34488                                
L34488:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   16:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L36344                  L36344                
L34544:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$14)                
        sync.allrd                           ($0,$1,$2,$4,$5,$7,$8,$9,$12,$13,$15)                
        add (8|M0)               r3.0<1>:f     r57.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r114.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r108.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r108.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L34728                  L34728                
L34696:
        mov (8|M0)               r108.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L34728                  L36224                
L34728:
        join (8|M0)                          L36224                                
L34744:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r108.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L36224                  L36224                
L34776:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r108.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L35464                  L35464                
L34808:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r108.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L34904                  L34904                
L34840:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r108.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r108.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L34904                  L36224                
L34904:
        join (8|M0)                          L35464                                
L34920:
        mul (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$6}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$7}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r108.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L35464                  L36224                
L35464:
        join (8|M0)                          L36224                                
L35480:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r108.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r108.0<1;1,0>:f   r108.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r108.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r108.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r108.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r108.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$10}
        add (8|M0)               acc1.0<1>:f   r108.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$3}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$0}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$4.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r108.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L36224:
        join (8|M0)                          L36344                                
L36240:
        add (8|M0)               acc0.0<1>:f   r108.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r114.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L36344:
        join (8|M0)                          L36360                                
L36360:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   17:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L38232                  L38232                
L36416:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$3)                
        sync.allrd                           ($0,$1,$4,$5,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r58.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r113.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r56.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L36608                  L36608                
L36576:
        mov (8|M0)               r56.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L36608                  L38112                
L36608:
        join (8|M0)                          L38112                                
L36624:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r56.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L38112                  L38112                
L36656:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r56.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L37352                  L37352                
L36688:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r56.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L36784                  L36784                
L36720:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r56.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r56.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L36784                  L38112                
L36784:
        join (8|M0)                          L37352                                
L36800:
        mul (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$11}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$12}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r56.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L37352                  L38112                
L37352:
        join (8|M0)                          L38112                                
L37368:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r56.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    r56.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r56.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r56.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r56.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r56.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$9}
        add (8|M0)               acc1.0<1>:f   r56.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$8}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$5}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$13.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r56.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L38112:
        join (8|M0)                          L38232                                
L38128:
        add (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r113.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L38232:
        join (8|M0)                          L38248                                
L38248:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   18:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L40112                  L40112                
L38304:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$7)                
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r59.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r112.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r55.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L38496                  L38496                
L38464:
        mov (8|M0)               r55.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L38496                  L39992                
L38496:
        join (8|M0)                          L39992                                
L38512:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r55.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L39992                  L39992                
L38544:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r55.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L39232                  L39232                
L38576:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r55.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L38672                  L38672                
L38608:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r55.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r55.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L38672                  L39992                
L38672:
        join (8|M0)                          L39232                                
L38688:
        mul (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$10}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$3}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r55.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L39232                  L39992                
L39232:
        join (8|M0)                          L39992                                
L39248:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r55.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    r55.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r55.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r55.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r55.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r55.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$4}
        add (8|M0)               acc1.0<1>:f   r55.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$0}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$15}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$1.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$15.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$2}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r55.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L39992:
        join (8|M0)                          L40112                                
L40008:
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r112.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L40112:
        join (8|M0)                          L40128                                
L40128:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   19:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L42000                  L42000                
L40184:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$12)                
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r60.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r111.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r54.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L40376                  L40376                
L40344:
        mov (8|M0)               r54.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L40376                  L41880                
L40376:
        join (8|M0)                          L41880                                
L40392:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r54.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L41880                  L41880                
L40424:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r54.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L41120                  L41120                
L40456:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r54.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L40552                  L40552                
L40488:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r54.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r54.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L40552                  L41880                
L40552:
        join (8|M0)                          L41120                                
L40568:
        mul (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$8}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r54.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L41120                  L41880                
L41120:
        join (8|M0)                          L41880                                
L41136:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r54.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    r54.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r54.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r54.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r54.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r54.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$13}
        add (8|M0)               acc1.0<1>:f   r54.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$5}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$14}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$6}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$14.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$7}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r54.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L41880:
        join (8|M0)                          L42000                                
L41896:
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r111.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L42000:
        join (8|M0)                          L42016                                
L42016:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   20:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L43872                  L43872                
L42072:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$3.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r61.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r110.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r53.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L42256                  L42256                
L42224:
        mov (8|M0)               r53.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L42256                  L43752                
L42256:
        join (8|M0)                          L43752                                
L42272:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r53.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L43752                  L43752                
L42304:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r53.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L42992                  L42992                
L42336:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r53.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L42432                  L42432                
L42368:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r53.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r53.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L42432                  L43752                
L42432:
        join (8|M0)                          L42992                                
L42448:
        mul (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$4}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$0}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r53.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L42992                  L43752                
L42992:
        join (8|M0)                          L43752                                
L43008:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r53.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r53.0<1;1,0>:f    r53.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r53.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r53.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r53.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r53.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$1}
        add (8|M0)               acc1.0<1>:f   r53.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$15}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$11}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$2.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$12}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r53.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L43752:
        join (8|M0)                          L43872                                
L43768:
        add (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r110.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L43872:
        join (8|M0)                          L43888                                
L43888:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   21:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L45760                  L45760                
L43944:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$8)                
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r62.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r109.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r52.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r52.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L44136                  L44136                
L44104:
        mov (8|M0)               r52.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L44136                  L45640                
L44136:
        join (8|M0)                          L45640                                
L44152:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r52.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L45640                  L45640                
L44184:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r52.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L44880                  L44880                
L44216:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r52.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L44312                  L44312                
L44248:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r52.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r52.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L44312                  L45640                
L44312:
        join (8|M0)                          L44880                                
L44328:
        mul (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$13}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r52.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L44880                  L45640                
L44880:
        join (8|M0)                          L45640                                
L44896:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r52.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    r52.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r52.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r52.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r52.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r52.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$14}
        add (8|M0)               acc1.0<1>:f   r52.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$6}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$10}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$7.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$10.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r52.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L45640:
        join (8|M0)                          L45760                                
L45656:
        add (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r109.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L45760:
        join (8|M0)                          L45776                                
L45776:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   22:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L47640                  L47640                
L45832:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$3)                
        sync.allrd                           ($1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r63.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r108.0<1>:f   r3.0<1;1,0>:f     0.5:f               {Compacted}
        sync.nop                             null                             {Compacted,$5.dst}
        mul (8|M0)               r51.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L46024                  L46024                
L45992:
        mov (8|M0)               r51.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L46024                  L47520                
L46024:
        join (8|M0)                          L47520                                
L46040:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r51.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L47520                  L47520                
L46072:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r51.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L46760                  L46760                
L46104:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r51.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L46200                  L46200                
L46136:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r51.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r51.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L46200                  L47520                
L46200:
        join (8|M0)                          L46760                                
L46216:
        mul (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$1}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r51.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L46760                  L47520                
L46760:
        join (8|M0)                          L47520                                
L46776:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r51.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    r51.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r51.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r51.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r51.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r51.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r51.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$11}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r51.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L47520:
        join (8|M0)                          L47640                                
L47536:
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r108.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L47640:
        join (8|M0)                          L47656                                
L47656:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   23:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L49520                  L49520                
L47712:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$5)                
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r64.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r57.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r50.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L47896                  L47896                
L47864:
        mov (8|M0)               r50.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L47896                  L49400                
L47896:
        join (8|M0)                          L49400                                
L47912:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r50.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L49400                  L49400                
L47944:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r50.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L48640                  L48640                
L47976:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r50.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L48072                  L48072                
L48008:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r50.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r50.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L48072                  L49400                
L48072:
        join (8|M0)                          L48640                                
L48088:
        mul (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$14}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$6}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r50.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L48640                  L49400                
L48640:
        join (8|M0)                          L49400                                
L48656:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r50.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    r50.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r50.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r50.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r50.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r50.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$7}
        add (8|M0)               acc1.0<1>:f   r50.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$10}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$4}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$3.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$4.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$0}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r50.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L49400:
        join (8|M0)                          L49520                                
L49416:
        add (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r57.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L49520:
        join (8|M0)                          L49536                                
L49536:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   24:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L51392                  L51392                
L49592:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($6,$15)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$10,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r65.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r56.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        mul (8|M0)               r49.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r49.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L49776                  L49776                
L49744:
        mov (8|M0)               r49.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L49776                  L51272                
L49776:
        join (8|M0)                          L51272                                
L49792:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r49.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L51272                  L51272                
L49824:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r49.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L50512                  L50512                
L49856:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r49.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L49952                  L49952                
L49888:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r49.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r49.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L49952                  L51272                
L49952:
        join (8|M0)                          L50512                                
L49968:
        mul (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r49.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L50512                  L51272                
L50512:
        join (8|M0)                          L51272                                
L50528:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r49.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r49.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r49.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r49.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r49.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$12}
        add (8|M0)               acc1.0<1>:f   r49.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$9}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$13}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$8.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r49.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L51272:
        join (8|M0)                          L51392                                
L51288:
        add (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r56.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L51392:
        join (8|M0)                          L51408                                
L51408:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   25:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L53272                  L53272                
L51464:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r66.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r55.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r48.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L51648                  L51648                
L51616:
        mov (8|M0)               r48.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L51648                  L53152                
L51648:
        join (8|M0)                          L53152                                
L51664:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r48.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L53152                  L53152                
L51696:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r48.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L52392                  L52392                
L51728:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r48.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L51824                  L51824                
L51760:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r48.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r48.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L51824                  L53152                
L51824:
        join (8|M0)                          L52392                                
L51840:
        mul (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$7}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r48.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L52392                  L53152                
L52392:
        join (8|M0)                          L53152                                
L52408:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r48.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    r48.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r48.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r48.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r48.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r48.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$3}
        add (8|M0)               acc1.0<1>:f   r48.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$4}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$1}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r48.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L53152:
        join (8|M0)                          L53272                                
L53168:
        add (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r55.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L53272:
        join (8|M0)                          L53288                                
L53288:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   26:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L55144                  L55144                
L53344:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r67.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r54.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r47.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L53528                  L53528                
L53496:
        mov (8|M0)               r47.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L53528                  L55024                
L53528:
        join (8|M0)                          L55024                                
L53544:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r47.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L55024                  L55024                
L53576:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r47.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L54264                  L54264                
L53608:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r47.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L53704                  L53704                
L53640:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r47.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r47.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L53704                  L55024                
L53704:
        join (8|M0)                          L54264                                
L53720:
        mul (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$12}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r47.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L54264                  L55024                
L54264:
        join (8|M0)                          L55024                                
L54280:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r47.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    r47.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r47.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r47.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r47.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r47.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$8}
        add (8|M0)               acc1.0<1>:f   r47.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$13}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$14}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r47.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L55024:
        join (8|M0)                          L55144                                
L55040:
        add (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r54.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L55144:
        join (8|M0)                          L55160                                
L55160:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   27:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L57032                  L57032                
L55216:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($6,$10)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r68.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r53.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r46.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L55408                  L55408                
L55376:
        mov (8|M0)               r46.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L55408                  L56912                
L55408:
        join (8|M0)                          L56912                                
L55424:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r46.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L56912                  L56912                
L55456:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r46.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L56152                  L56152                
L55488:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r46.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L55584                  L55584                
L55520:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r46.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r46.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L55584                  L56912                
L55584:
        join (8|M0)                          L56152                                
L55600:
        mul (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$4}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r46.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L56152                  L56912                
L56152:
        join (8|M0)                          L56912                                
L56168:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r46.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    r46.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r46.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r46.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r46.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r46.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$0}
        add (8|M0)               acc1.0<1>:f   r46.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$15.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r46.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L56912:
        join (8|M0)                          L57032                                
L56928:
        add (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r53.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L57032:
        join (8|M0)                          L57048                                
L57048:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   28:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L58912                  L58912                
L57104:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($6,$9)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r69.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r52.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r45.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r45.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L57296                  L57296                
L57264:
        mov (8|M0)               r45.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L57296                  L58792                
L57296:
        join (8|M0)                          L58792                                
L57312:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r45.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L58792                  L58792                
L57344:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r45.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L58032                  L58032                
L57376:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r45.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L57472                  L57472                
L57408:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r45.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r45.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L57472                  L58792                
L57472:
        join (8|M0)                          L58032                                
L57488:
        mul (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$8}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$13}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r45.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L58032                  L58792                
L58032:
        join (8|M0)                          L58792                                
L58048:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r45.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    r45.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r45.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r45.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r45.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r45.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$5}
        add (8|M0)               acc1.0<1>:f   r45.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$14}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$7}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$6.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L58792:
        join (8|M0)                          L58912                                
L58808:
        add (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r52.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L58912:
        join (8|M0)                          L58928                                
L58928:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   29:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L60800                  L60800                
L58984:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$6)                
        sync.allrd                           ($0,$1,$2,$3,$5,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r70.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r51.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r44.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r44.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L59176                  L59176                
L59144:
        mov (8|M0)               r44.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L59176                  L60680                
L59176:
        join (8|M0)                          L60680                                
L59192:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r44.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L60680                  L60680                
L59224:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r44.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L59920                  L59920                
L59256:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r44.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L59352                  L59352                
L59288:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r44.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r44.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L59352                  L60680                
L59352:
        join (8|M0)                          L59920                                
L59368:
        mul (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$0}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r44.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L59920                  L60680                
L59920:
        join (8|M0)                          L60680                                
L59936:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r44.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r44.0<1;1,0>:f    r44.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r44.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r44.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r44.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r44.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$15}
        add (8|M0)               acc1.0<1>:f   r44.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$12}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$11.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r44.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L60680:
        join (8|M0)                          L60800                                
L60696:
        add (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r51.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L60800:
        join (8|M0)                          L60816                                
L60816:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   30:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L62680                  L62680                
L60872:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($6,$13)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$10,$12,$14,$15)                
        add (8|M0)               r3.0<1>:f     r71.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r50.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r43.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L61064                  L61064                
L61032:
        mov (8|M0)               r43.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L61064                  L62560                
L61064:
        join (8|M0)                          L62560                                
L61080:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r43.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L62560                  L62560                
L61112:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r43.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L61800                  L61800                
L61144:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r43.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L61240                  L61240                
L61176:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r43.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r43.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L61240                  L62560                
L61240:
        join (8|M0)                          L61800                                
L61256:
        mul (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$5}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$14}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r43.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L61800                  L62560                
L61800:
        join (8|M0)                          L62560                                
L61816:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r43.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    r43.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r43.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r43.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r43.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r43.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$6}
        add (8|M0)               acc1.0<1>:f   r43.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$7}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$3}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$10.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$3.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r43.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L62560:
        join (8|M0)                          L62680                                
L62576:
        add (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r50.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L62680:
        join (8|M0)                          L62696                                
L62696:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   31:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L64568                  L64568                
L62752:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$6)                
        sync.allrd                           ($0,$2,$3,$4,$5,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r72.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r49.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$5.dst}
        sync.nop                             null                             {Compacted,$8.dst}
        mul (8|M0)               r42.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r42.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L62944                  L62944                
L62912:
        mov (8|M0)               r42.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L62944                  L64448                
L62944:
        join (8|M0)                          L64448                                
L62960:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r42.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L64448                  L64448                
L62992:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r42.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L63688                  L63688                
L63024:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r42.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L63120                  L63120                
L63056:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r42.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r42.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L63120                  L64448                
L63120:
        join (8|M0)                          L63688                                
L63136:
        mul (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$15}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r42.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L63688                  L64448                
L63688:
        join (8|M0)                          L64448                                
L63704:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r42.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r42.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r42.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r42.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r42.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r42.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$11}
        add (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$12}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$8}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$8.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$13}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r42.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L64448:
        join (8|M0)                          L64568                                
L64464:
        add (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r49.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L64568:
        join (8|M0)                          L64584                                
L64584:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   32:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L66440                  L66440                
L64640:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($7,$14)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$8,$9,$10,$12,$13,$15)                
        add (8|M0)               r3.0<1>:f     r73.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r48.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r41.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r41.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L64824                  L64824                
L64792:
        mov (8|M0)               r41.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L64824                  L66320                
L64824:
        join (8|M0)                          L66320                                
L64840:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r41.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L66320                  L66320                
L64872:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r41.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L65560                  L65560                
L64904:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r41.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L65000                  L65000                
L64936:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r41.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r41.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L65000                  L66320                
L65000:
        join (8|M0)                          L65560                                
L65016:
        mul (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$6}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$7}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r41.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L65560                  L66320                
L65560:
        join (8|M0)                          L66320                                
L65576:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r41.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    r41.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r41.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r41.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r41.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r41.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$10}
        add (8|M0)               acc1.0<1>:f   r41.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$3}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$0}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$4.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L66320:
        join (8|M0)                          L66440                                
L66336:
        add (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r48.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L66440:
        join (8|M0)                          L66456                                
L66456:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   33:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L68320                  L68320                
L66512:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$7)                
        sync.allrd                           ($0,$1,$3,$4,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r74.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r47.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r40.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r40.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L66696                  L66696                
L66664:
        mov (8|M0)               r40.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L66696                  L68200                
L66696:
        join (8|M0)                          L68200                                
L66712:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r40.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L68200                  L68200                
L66744:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r40.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L67440                  L67440                
L66776:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r40.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L66872                  L66872                
L66808:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r40.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r40.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L66872                  L68200                
L66872:
        join (8|M0)                          L67440                                
L66888:
        mul (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$11}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$12}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r40.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L67440                  L68200                
L67440:
        join (8|M0)                          L68200                                
L67456:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r40.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    r40.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r40.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r40.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r40.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r40.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$9}
        add (8|M0)               acc1.0<1>:f   r40.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$8}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$5}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$13.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L68200:
        join (8|M0)                          L68320                                
L68216:
        add (8|M0)               acc0.0<1>:f   r40.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r47.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L68320:
        join (8|M0)                          L68336                                
L68336:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   34:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L70184                  L70184                
L68392:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$7.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r75.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r46.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r39.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r39.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L68568                  L68568                
L68536:
        mov (8|M0)               r39.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L68568                  L70064                
L68568:
        join (8|M0)                          L70064                                
L68584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r39.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L70064                  L70064                
L68616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r39.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L69304                  L69304                
L68648:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r39.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L68744                  L68744                
L68680:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r39.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r39.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L68744                  L70064                
L68744:
        join (8|M0)                          L69304                                
L68760:
        mul (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$10}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$3}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r39.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L69304                  L70064                
L69304:
        join (8|M0)                          L70064                                
L69320:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r39.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    r39.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r39.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r39.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r39.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r39.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$4}
        add (8|M0)               acc1.0<1>:f   r39.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$0}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$15}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$1.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$15.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$2}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r39.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L70064:
        join (8|M0)                          L70184                                
L70080:
        add (8|M0)               acc0.0<1>:f   r39.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r46.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L70184:
        join (8|M0)                          L70200                                
L70200:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   35:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L72064                  L72064                
L70256:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($7,$12)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$8,$9,$10,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r76.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r45.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r38.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r38.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L70440                  L70440                
L70408:
        mov (8|M0)               r38.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L70440                  L71944                
L70440:
        join (8|M0)                          L71944                                
L70456:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r38.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L71944                  L71944                
L70488:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r38.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L71184                  L71184                
L70520:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r38.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L70616                  L70616                
L70552:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r38.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r38.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L70616                  L71944                
L70616:
        join (8|M0)                          L71184                                
L70632:
        mul (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$8}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r38.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L71184                  L71944                
L71184:
        join (8|M0)                          L71944                                
L71200:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r38.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    r38.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r38.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r38.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r38.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r38.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$13}
        add (8|M0)               acc1.0<1>:f   r38.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$5}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$14}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$6}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$14.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$7}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L71944:
        join (8|M0)                          L72064                                
L71960:
        add (8|M0)               acc0.0<1>:f   r38.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L72064:
        join (8|M0)                          L72080                                
L72080:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   36:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L73936                  L73936                
L72136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$7)                
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r77.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r44.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r37.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r37.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L72320                  L72320                
L72288:
        mov (8|M0)               r37.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L72320                  L73816                
L72320:
        join (8|M0)                          L73816                                
L72336:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r37.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L73816                  L73816                
L72368:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r37.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L73056                  L73056                
L72400:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r37.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L72496                  L72496                
L72432:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r37.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r37.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L72496                  L73816                
L72496:
        join (8|M0)                          L73056                                
L72512:
        mul (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$4}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$0}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r37.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L73056                  L73816                
L73056:
        join (8|M0)                          L73816                                
L73072:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r37.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r37.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r37.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r37.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r37.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$1}
        add (8|M0)               acc1.0<1>:f   r37.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$15}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$11}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$2.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$12}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L73816:
        join (8|M0)                          L73936                                
L73832:
        add (8|M0)               acc0.0<1>:f   r37.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r44.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L73936:
        join (8|M0)                          L73952                                
L73952:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   37:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L75816                  L75816                
L74008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($7,$8)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r78.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r43.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r36.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r36.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L74192                  L74192                
L74160:
        mov (8|M0)               r36.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L74192                  L75696                
L74192:
        join (8|M0)                          L75696                                
L74208:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r36.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L75696                  L75696                
L74240:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r36.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L74936                  L74936                
L74272:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r36.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L74368                  L74368                
L74304:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r36.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r36.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L74368                  L75696                
L74368:
        join (8|M0)                          L74936                                
L74384:
        mul (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$13}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r36.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L74936                  L75696                
L74936:
        join (8|M0)                          L75696                                
L74952:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r36.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    r36.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r36.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r36.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r36.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r36.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$14}
        add (8|M0)               acc1.0<1>:f   r36.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$6}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$10}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$7.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$10.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L75696:
        join (8|M0)                          L75816                                
L75712:
        add (8|M0)               acc0.0<1>:f   r36.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r43.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L75816:
        join (8|M0)                          L75832                                
L75832:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   38:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L77688                  L77688                
L75888:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$7)                
        sync.allrd                           ($1,$2,$3,$4,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r79.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r42.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r35.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r35.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L76072                  L76072                
L76040:
        mov (8|M0)               r35.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L76072                  L77568                
L76072:
        join (8|M0)                          L77568                                
L76088:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r35.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L77568                  L77568                
L76120:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r35.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L76808                  L76808                
L76152:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r35.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L76248                  L76248                
L76184:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r35.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r35.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L76248                  L77568                
L76248:
        join (8|M0)                          L76808                                
L76264:
        mul (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$1}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r35.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L76808                  L77568                
L76808:
        join (8|M0)                          L77568                                
L76824:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r35.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    r35.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r35.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r35.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r35.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r35.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$11}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r35.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L77568:
        join (8|M0)                          L77688                                
L77584:
        add (8|M0)               acc0.0<1>:f   r35.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r42.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L77688:
        join (8|M0)                          L77704                                
L77704:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   39:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L79568                  L79568                
L77760:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($5,$7)                
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r80.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r41.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted,$8.dst}
        mul (8|M0)               r34.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r34.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L77944                  L77944                
L77912:
        mov (8|M0)               r34.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L77944                  L79448                
L77944:
        join (8|M0)                          L79448                                
L77960:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r34.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L79448                  L79448                
L77992:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r34.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L78688                  L78688                
L78024:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r34.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L78120                  L78120                
L78056:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r34.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r34.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L78120                  L79448                
L78120:
        join (8|M0)                          L78688                                
L78136:
        mul (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$14}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$6}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r34.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L78688                  L79448                
L78688:
        join (8|M0)                          L79448                                
L78704:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r34.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r34.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r34.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r34.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r34.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r34.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$7}
        add (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$10}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$4}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$3.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$4.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$0}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L79448:
        join (8|M0)                          L79568                                
L79464:
        add (8|M0)               acc0.0<1>:f   r34.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r41.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L79568:
        join (8|M0)                          L79584                                
L79584:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   40:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L81440                  L81440                
L79640:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($10,$15)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r81.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r40.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r33.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L79824                  L79824                
L79792:
        mov (8|M0)               r33.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L79824                  L81320                
L79824:
        join (8|M0)                          L81320                                
L79840:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r33.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L81320                  L81320                
L79872:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r33.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L80560                  L80560                
L79904:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r33.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L80000                  L80000                
L79936:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r33.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r33.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L80000                  L81320                
L80000:
        join (8|M0)                          L80560                                
L80016:
        mul (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L80560                  L81320                
L80560:
        join (8|M0)                          L81320                                
L80576:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r33.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r33.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r33.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r33.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r33.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$12}
        add (8|M0)               acc1.0<1>:f   r33.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$9}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$13}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$8.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r33.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L81320:
        join (8|M0)                          L81440                                
L81336:
        add (8|M0)               acc0.0<1>:f   r33.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r40.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L81440:
        join (8|M0)                          L81456                                
L81456:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   41:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L83320                  L83320                
L81512:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($6,$10)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r82.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r39.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r32.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r32.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L81696                  L81696                
L81664:
        mov (8|M0)               r32.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L81696                  L83200                
L81696:
        join (8|M0)                          L83200                                
L81712:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r32.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L83200                  L83200                
L81744:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r32.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L82440                  L82440                
L81776:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r32.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L81872                  L81872                
L81808:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r32.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r32.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L81872                  L83200                
L81872:
        join (8|M0)                          L82440                                
L81888:
        mul (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$7}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r32.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L82440                  L83200                
L82440:
        join (8|M0)                          L83200                                
L82456:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r32.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    r32.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r32.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r32.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r32.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r32.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$3}
        add (8|M0)               acc1.0<1>:f   r32.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$4}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$1}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r32.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L83200:
        join (8|M0)                          L83320                                
L83216:
        add (8|M0)               acc0.0<1>:f   r32.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r39.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L83320:
        join (8|M0)                          L83336                                
L83336:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   42:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L85184                  L85184                
L83392:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r83.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r38.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r31.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r31.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L83568                  L83568                
L83536:
        mov (8|M0)               r31.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L83568                  L85064                
L83568:
        join (8|M0)                          L85064                                
L83584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r31.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L85064                  L85064                
L83616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r31.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L84304                  L84304                
L83648:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r31.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L83744                  L83744                
L83680:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r31.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r31.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L83744                  L85064                
L83744:
        join (8|M0)                          L84304                                
L83760:
        mul (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$12}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r31.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L84304                  L85064                
L84304:
        join (8|M0)                          L85064                                
L84320:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r31.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r31.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r31.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r31.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r31.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$8}
        add (8|M0)               acc1.0<1>:f   r31.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$13}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$14}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r31.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L85064:
        join (8|M0)                          L85184                                
L85080:
        add (8|M0)               acc0.0<1>:f   r31.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r38.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L85184:
        join (8|M0)                          L85200                                
L85200:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   43:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L87056                  L87056                
L85256:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r84.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r37.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r30.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r30.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L85432                  L85432                
L85400:
        mov (8|M0)               r30.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L85432                  L86936                
L85432:
        join (8|M0)                          L86936                                
L85448:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r30.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L86936                  L86936                
L85480:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r30.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L86176                  L86176                
L85512:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r30.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L85608                  L85608                
L85544:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r30.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r30.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L85608                  L86936                
L85608:
        join (8|M0)                          L86176                                
L85624:
        mul (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$4}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L86176                  L86936                
L86176:
        join (8|M0)                          L86936                                
L86192:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r30.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    r30.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r30.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r30.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r30.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r30.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$0}
        add (8|M0)               acc1.0<1>:f   r30.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$15.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r30.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L86936:
        join (8|M0)                          L87056                                
L86952:
        add (8|M0)               acc0.0<1>:f   r30.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r37.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L87056:
        join (8|M0)                          L87072                                
L87072:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   44:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L88928                  L88928                
L87128:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($9,$10)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r85.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r36.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r29.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r29.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L87312                  L87312                
L87280:
        mov (8|M0)               r29.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L87312                  L88808                
L87312:
        join (8|M0)                          L88808                                
L87328:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r29.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L88808                  L88808                
L87360:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r29.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L88048                  L88048                
L87392:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r29.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L87488                  L87488                
L87424:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r29.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r29.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L87488                  L88808                
L87488:
        join (8|M0)                          L88048                                
L87504:
        mul (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$8}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$13}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L88048                  L88808                
L88048:
        join (8|M0)                          L88808                                
L88064:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r29.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r29.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r29.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r29.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r29.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$5}
        add (8|M0)               acc1.0<1>:f   r29.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$14}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$7}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$6.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r29.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L88808:
        join (8|M0)                          L88928                                
L88824:
        add (8|M0)               acc0.0<1>:f   r29.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r36.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L88928:
        join (8|M0)                          L88944                                
L88944:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   45:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L90808                  L90808                
L89000:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$10)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r86.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r35.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r28.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r28.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L89184                  L89184                
L89152:
        mov (8|M0)               r28.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L89184                  L90688                
L89184:
        join (8|M0)                          L90688                                
L89200:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r28.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L90688                  L90688                
L89232:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r28.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L89928                  L89928                
L89264:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r28.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L89360                  L89360                
L89296:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r28.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r28.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L89360                  L90688                
L89360:
        join (8|M0)                          L89928                                
L89376:
        mul (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$0}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r28.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L89928                  L90688                
L89928:
        join (8|M0)                          L90688                                
L89944:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r28.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    r28.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r28.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r28.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r28.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r28.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$15}
        add (8|M0)               acc1.0<1>:f   r28.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$12}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$11.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L90688:
        join (8|M0)                          L90808                                
L90704:
        add (8|M0)               acc0.0<1>:f   r28.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r35.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L90808:
        join (8|M0)                          L90824                                
L90824:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   46:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L92680                  L92680                
L90880:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($10,$13)                
        sync.allrd                           ($0,$1,$2,$3,$4,$5,$6,$7,$8,$9,$12,$14,$15)                
        add (8|M0)               r3.0<1>:f     r87.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r34.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r27.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r27.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L91064                  L91064                
L91032:
        mov (8|M0)               r27.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L91064                  L92560                
L91064:
        join (8|M0)                          L92560                                
L91080:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r27.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L92560                  L92560                
L91112:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r27.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L91800                  L91800                
L91144:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r27.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L91240                  L91240                
L91176:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r27.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r27.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L91240                  L92560                
L91240:
        join (8|M0)                          L91800                                
L91256:
        mul (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$5}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$14}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L91800                  L92560                
L91800:
        join (8|M0)                          L92560                                
L91816:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r27.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    r27.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r27.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r27.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r27.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r27.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$6}
        add (8|M0)               acc1.0<1>:f   r27.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$7}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$3}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$10.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$3.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r27.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L92560:
        join (8|M0)                          L92680                                
L92576:
        add (8|M0)               acc0.0<1>:f   r27.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r34.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L92680:
        join (8|M0)                          L92696                                
L92696:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   47:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L94560                  L94560                
L92752:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$10)                
        sync.allrd                           ($0,$2,$3,$4,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r88.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r33.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r25.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r25.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L92936                  L92936                
L92904:
        mov (8|M0)               r25.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L92936                  L94440                
L92936:
        join (8|M0)                          L94440                                
L92952:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r25.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L94440                  L94440                
L92984:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r25.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L93680                  L93680                
L93016:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r25.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L93112                  L93112                
L93048:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r25.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r25.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L93112                  L94440                
L93112:
        join (8|M0)                          L93680                                
L93128:
        mul (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$15}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$2}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r25.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L93680                  L94440                
L93680:
        join (8|M0)                          L94440                                
L93696:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r25.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    r25.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r25.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r25.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r25.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r25.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$11}
        add (8|M0)               acc1.0<1>:f   r25.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$12}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$8}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$8.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$13}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r25.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L94440:
        join (8|M0)                          L94560                                
L94456:
        add (8|M0)               acc0.0<1>:f   r25.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r33.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L94560:
        join (8|M0)                          L94576                                
L94576:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   48:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L96432                  L96432                
L94632:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$14)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$15)                
        add (8|M0)               r3.0<1>:f     r89.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r32.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r24.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L94816                  L94816                
L94784:
        mov (8|M0)               r24.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L94816                  L96312                
L94816:
        join (8|M0)                          L96312                                
L94832:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r24.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L96312                  L96312                
L94864:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r24.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L95552                  L95552                
L94896:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r24.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L94992                  L94992                
L94928:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r24.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r24.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L94992                  L96312                
L94992:
        join (8|M0)                          L95552                                
L95008:
        mul (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$6}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$7}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L95552                  L96312                
L95552:
        join (8|M0)                          L96312                                
L95568:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r24.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    r24.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r24.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r24.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r24.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r24.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$10}
        add (8|M0)               acc1.0<1>:f   r24.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$3}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$0}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$4.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$0.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$1}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r24.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L96312:
        join (8|M0)                          L96432                                
L96328:
        add (8|M0)               acc0.0<1>:f   r24.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r32.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L96432:
        join (8|M0)                          L96448                                
L96448:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   49:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L98312                  L98312                
L96504:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($2,$4)                
        sync.allrd                           ($0,$1,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r90.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r31.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r23.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L96688                  L96688                
L96656:
        mov (8|M0)               r23.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L96688                  L98192                
L96688:
        join (8|M0)                          L98192                                
L96704:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r23.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L98192                  L98192                
L96736:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r23.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L97432                  L97432                
L96768:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r23.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L96864                  L96864                
L96800:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r23.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r23.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L96864                  L98192                
L96864:
        join (8|M0)                          L97432                                
L96880:
        mul (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$11}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$12}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L97432                  L98192                
L97432:
        join (8|M0)                          L98192                                
L97448:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r23.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    r23.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r23.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r23.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r23.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r23.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$9}
        add (8|M0)               acc1.0<1>:f   r23.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$8}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$13}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$5}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$13.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$5.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$14}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r23.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L98192:
        join (8|M0)                          L98312                                
L98208:
        add (8|M0)               acc0.0<1>:f   r23.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r31.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L98312:
        join (8|M0)                          L98328                                
L98328:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   50:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L100184                  L100184                
L98384:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$7)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r91.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r30.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r22.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L98568                  L98568                
L98536:
        mov (8|M0)               r22.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L98568                  L100064                
L98568:
        join (8|M0)                          L100064                                
L98584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r22.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L100064                  L100064                
L98616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r22.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L99304                  L99304                
L98648:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r22.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L98744                  L98744                
L98680:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r22.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r22.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L98744                  L100064                
L98744:
        join (8|M0)                          L99304                                
L98760:
        mul (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$10}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$3}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r22.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L99304                  L100064                
L99304:
        join (8|M0)                          L100064                                
L99320:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r22.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    r22.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r22.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r22.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r22.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r22.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$4}
        add (8|M0)               acc1.0<1>:f   r22.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$0}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$1}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$15}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$1.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$15.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$2}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r22.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L100064:
        join (8|M0)                          L100184                                
L100080:
        add (8|M0)               acc0.0<1>:f   r22.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r30.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L100184:
        join (8|M0)                          L100200                                
L100200:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   51:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L102064                  L102064                
L100256:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$12)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r92.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r29.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r21.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L100440                  L100440                
L100408:
        mov (8|M0)               r21.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L100440                  L101944                
L100440:
        join (8|M0)                          L101944                                
L100456:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r21.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L101944                  L101944                
L100488:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r21.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L101184                  L101184                
L100520:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r21.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L100616                  L100616                
L100552:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r21.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r21.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L100616                  L101944                
L100616:
        join (8|M0)                          L101184                                
L100632:
        mul (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$9}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$8}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L101184                  L101944                
L101184:
        join (8|M0)                          L101944                                
L101200:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r21.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r21.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r21.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r21.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r21.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$13}
        add (8|M0)               acc1.0<1>:f   r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$5}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$14}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$6}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$14.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$6.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$7}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r21.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L101944:
        join (8|M0)                          L102064                                
L101960:
        add (8|M0)               acc0.0<1>:f   r21.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r29.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L102064:
        join (8|M0)                          L102080                                
L102080:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   52:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L103936                  L103936                
L102136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($3,$4)                
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r93.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r28.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r20.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L102320                  L102320                
L102288:
        mov (8|M0)               r20.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L102320                  L103816                
L102320:
        join (8|M0)                          L103816                                
L102336:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r20.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L103816                  L103816                
L102368:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r20.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L103056                  L103056                
L102400:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r20.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L102496                  L102496                
L102432:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r20.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r20.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L102496                  L103816                
L102496:
        join (8|M0)                          L103056                                
L102512:
        mul (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$4}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$0}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L103056                  L103816                
L103056:
        join (8|M0)                          L103816                                
L103072:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r20.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    r20.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r20.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r20.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r20.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r20.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$1}
        add (8|M0)               acc1.0<1>:f   r20.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$15}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$2}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$11}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$2.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$12}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r20.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L103816:
        join (8|M0)                          L103936                                
L103832:
        add (8|M0)               acc0.0<1>:f   r20.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r28.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L103936:
        join (8|M0)                          L103952                                
L103952:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   53:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L105816                  L105816                
L104008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$8)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r94.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r27.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r19.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted,A@1}
(f0.0)  goto (8|M0)                          L104192                  L104192                
L104160:
        mov (8|M0)               r19.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L104192                  L105696                
L104192:
        join (8|M0)                          L105696                                
L104208:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r19.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L105696                  L105696                
L104240:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r19.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L104936                  L104936                
L104272:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r19.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L104368                  L104368                
L104304:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r19.0<1;1,0>:f    0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r19.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L104368                  L105696                
L104368:
        join (8|M0)                          L104936                                
L104384:
        mul (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$13}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$5}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r19.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L104936                  L105696                
L104936:
        join (8|M0)                          L105696                                
L104952:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r19.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    r19.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r19.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r19.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r19.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r19.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$14}
        add (8|M0)               acc1.0<1>:f   r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$6}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$7}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$10}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$7.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$10.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$3}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r19.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L105696:
        join (8|M0)                          L105816                                
L105712:
        add (8|M0)               acc0.0<1>:f   r19.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r27.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L105816:
        join (8|M0)                          L105832                                
L105832:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   54:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L107688                  L107688                
L105888:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($0,$4)                
        sync.allrd                           ($1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r95.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r26.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r18.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L106072                  L106072                
L106040:
        mov (8|M0)               r18.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L106072                  L107568                
L106072:
        join (8|M0)                          L107568                                
L106088:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r18.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L107568                  L107568                
L106120:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r18.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L106808                  L106808                
L106152:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r18.0<1;1,0>:f  0x41987E0C:f            {A@7}
(f0.1)  goto (8|M0)                          L106248                  L106248                
L106184:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r18.0<1;1,0>:f    0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r18.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L106248                  L107568                
L106248:
        join (8|M0)                          L106808                                
L106264:
        mul (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$1}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$15}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r18.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L106808                  L107568                
L106808:
        join (8|M0)                          L107568                                
L106824:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r18.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    r18.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r18.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r18.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r18.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r18.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$11}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$12}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$9}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$12.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$9.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$8}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r18.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L107568:
        join (8|M0)                          L107688                                
L107584:
        add (8|M0)               acc0.0<1>:f   r18.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r26.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L107688:
        join (8|M0)                          L107704                                
L107704:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   55:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L109568                  L109568                
L107760:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$5)                
        sync.allrd                           ($0,$1,$2,$3,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r96.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r25.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L107944                  L107944                
L107912:
        mov (8|M0)               r17.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L107944                  L109448                
L107944:
        join (8|M0)                          L109448                                
L107960:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r17.0<1;1,0>:f  9.227935e-04:f            {F@1}
(f1.1)  goto (8|M0)                          L109448                  L109448                
L107992:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r17.0<1;1,0>:f  0x3EACB527:f            {A@6}
(f1.0)  goto (8|M0)                          L108688                  L108688                
L108024:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r17.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L108120                  L108120                
L108056:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r17.0<1;1,0>:f    0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r17.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L108120                  L109448                
L108120:
        join (8|M0)                          L108688                                
L108136:
        mul (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$14}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$6}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r17.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L108688                  L109448                
L108688:
        join (8|M0)                          L109448                                
L108704:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r17.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r17.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r17.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r17.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r17.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$7}
        add (8|M0)               acc1.0<1>:f   r17.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$10}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$3}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$4}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$3.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$4.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$0}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r17.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L109448:
        join (8|M0)                          L109568                                
L109464:
        add (8|M0)               acc0.0<1>:f   r17.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r25.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L109568:
        join (8|M0)                          L109584                                
L109584:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   56:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L111440                  L111440                
L109640:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$15)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14)                
        add (8|M0)               r3.0<1>:f     r97.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r24.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r15.0<1>:f    acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,F@1}
(f0.0)  goto (8|M0)                          L109824                  L109824                
L109792:
        mov (8|M0)               r15.0<1>:f    qnan(0x3FFFFF):f                              
        goto (8|M0)                          L109824                  L111320                
L109824:
        join (8|M0)                          L111320                                
L109840:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r15.0<1;1,0>:f  9.227935e-04:f            {A@1}
(f1.1)  goto (8|M0)                          L111320                  L111320                
L109872:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r15.0<1;1,0>:f  0x3EACB527:f           
(f1.0)  goto (8|M0)                          L110560                  L110560                
L109904:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r15.0<1;1,0>:f  0x41987E0C:f           
(f0.1)  goto (8|M0)                          L110000                  L110000                
L109936:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r15.0<1;1,0>:f    0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r15.0<1>:f    r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L110000                  L111320                
L110000:
        join (8|M0)                          L110560                                
L110016:
        mul (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$2}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$11}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L110560                  L111320                
L110560:
        join (8|M0)                          L111320                                
L110576:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r15.0<1;0>:f  r106.3<0>:f     {F@1}
        mul (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r15.0<1;1,0>:f    0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r15.0<1;0>:f  acc0.0<1;0>:f    r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r15.0<1;1,0>:f    0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r15.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$12}
        add (8|M0)               acc1.0<1>:f   r15.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$9}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$8}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$13}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$8.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$13.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$5}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r15.0<1>:f    acc0.0<1;1,0>:f   1.0:f              
L111320:
        join (8|M0)                          L111440                                
L111336:
        add (8|M0)               acc0.0<1>:f   r15.0<1;1,0>:f    1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r24.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L111440:
        join (8|M0)                          L111456                                
L111456:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   57:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L113320                  L113320                
L111512:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$6)                
        sync.allrd                           ($0,$1,$2,$3,$5,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r98.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r23.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r127.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r127.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L111696                  L111696                
L111664:
        mov (8|M0)               r127.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L111696                  L113200                
L111696:
        join (8|M0)                          L113200                                
L111712:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r127.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L113200                  L113200                
L111744:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r127.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L112440                  L112440                
L111776:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r127.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L111872                  L111872                
L111808:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r127.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r127.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L111872                  L113200                
L111872:
        join (8|M0)                          L112440                                
L111888:
        mul (8|M0)               acc0.0<1>:f   r127.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$7}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$10}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r127.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L112440                  L113200                
L112440:
        join (8|M0)                          L113200                                
L112456:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r127.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r127.0<1;1,0>:f   r127.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r127.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r127.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r127.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r127.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$3}
        add (8|M0)               acc1.0<1>:f   r127.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$4}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$0}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$1}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$0.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$1.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$15}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r127.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L113200:
        join (8|M0)                          L113320                                
L113216:
        add (8|M0)               acc0.0<1>:f   r127.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r23.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L113320:
        join (8|M0)                          L113336                                
L113336:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   58:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L115184                  L115184                
L113392:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r99.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted,$11.dst}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r22.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r126.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r126.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L113568                  L113568                
L113536:
        mov (8|M0)               r126.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L113568                  L115064                
L113568:
        join (8|M0)                          L115064                                
L113584:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r126.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L115064                  L115064                
L113616:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r126.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L114304                  L114304                
L113648:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r126.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L113744                  L113744                
L113680:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r126.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r126.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L113744                  L115064                
L113744:
        join (8|M0)                          L114304                                
L113760:
        mul (8|M0)               acc0.0<1>:f   r126.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$12}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$9}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r126.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L114304                  L115064                
L114304:
        join (8|M0)                          L115064                                
L114320:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r126.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   r126.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r126.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r126.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r126.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r126.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$8}
        add (8|M0)               acc1.0<1>:f   r126.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$13}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$5}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$14}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$5.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$14.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$6}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r126.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L115064:
        join (8|M0)                          L115184                                
L115080:
        add (8|M0)               acc0.0<1>:f   r126.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r22.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L115184:
        join (8|M0)                          L115200                                
L115200:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   59:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L117064                  L117064                
L115256:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$10)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r100.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r21.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r125.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r125.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L115440                  L115440                
L115408:
        mov (8|M0)               r125.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L115440                  L116944                
L115440:
        join (8|M0)                          L116944                                
L115456:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r125.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L116944                  L116944                
L115488:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r125.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L116184                  L116184                
L115520:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r125.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L115616                  L115616                
L115552:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r125.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r125.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L115616                  L116944                
L115616:
        join (8|M0)                          L116184                                
L115632:
        mul (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$3}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$4}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r125.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L116184                  L116944                
L116184:
        join (8|M0)                          L116944                                
L116200:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r125.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   r125.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r125.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r125.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r125.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r125.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$0}
        add (8|M0)               acc1.0<1>:f   r125.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$1}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$15}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$2}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$15.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$2.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$11}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$11.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r125.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L116944:
        join (8|M0)                          L117064                                
L116960:
        add (8|M0)               acc0.0<1>:f   r125.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L117064:
        join (8|M0)                          L117080                                
L117080:
        cmp (8|M0)    (lt)f1.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   60:w               {Compacted}
(f1.1)  cmp (8|M0)    (lt)f1.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L118936                  L118936                
L117136:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$9)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r101.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r20.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r124.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r124.0<1;1,0>:f   r124.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L117320                  L117320                
L117288:
        mov (8|M0)               r124.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L117320                  L118816                
L117320:
        join (8|M0)                          L118816                                
L117336:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r124.0<1;1,0>:f  9.227935e-04:f           {A@1}
(f1.1)  goto (8|M0)                          L118816                  L118816                
L117368:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r124.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L118056                  L118056                
L117400:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r124.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L117496                  L117496                
L117432:
        cmp (8|M0)    (gt)f1.1   null<1>:f     r124.0<1;1,0>:f   0.0:f               {I@3}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.1)  sel (8|M0)               r124.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L117496                  L118816                
L117496:
        join (8|M0)                          L118056                                
L117512:
        mul (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$8}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@2}
(f1.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$13}
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r124.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L118056                  L118816                
L118056:
        join (8|M0)                          L118816                                
L118072:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r124.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   r124.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r124.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r124.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r124.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r124.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$5}
        add (8|M0)               acc1.0<1>:f   r124.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$14}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$6}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$7}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$6.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$7.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@2}
(f0.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {F@1}
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$10}
(W)     not (1|M0)               f0.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$10.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r124.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L118816:
        join (8|M0)                          L118936                                
L118832:
        add (8|M0)               acc0.0<1>:f   r124.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r20.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L118936:
        join (8|M0)                          L118952                                
L118952:
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   61:w               {Compacted}
(f0.0)  cmp (8|M0)    (lt)f0.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L120808                  L120808                
L119008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r102.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r19.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r123.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r123.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted,A@1}
(f0.0)  goto (8|M0)                          L119184                  L119184                
L119152:
        mov (8|M0)               r123.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L119184                  L120688                
L119184:
        join (8|M0)                          L120688                                
L119200:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r123.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L120688                  L120688                
L119232:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r123.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L119928                  L119928                
L119264:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r123.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L119360                  L119360                
L119296:
        cmp (8|M0)    (gt)f0.0   null<1>:f     r123.0<1;1,0>:f   0.0:f               {I@6}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.0)  sel (8|M0)               r123.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L119360                  L120688                
L119360:
        join (8|M0)                          L119928                                
L119376:
        mul (8|M0)               acc0.0<1>:f   r123.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$0}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w              
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f1.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r123.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L119928                  L120688                
L119928:
        join (8|M0)                          L120688                                
L119944:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r123.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   r123.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r123.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r123.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r123.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r123.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$15}
        add (8|M0)               acc1.0<1>:f   r123.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$2}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$11}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$12}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$11.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$12.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f1.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                              {F@1}
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$9}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$9.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f1.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f1.0)  cmp (8|M0)    (eq)f1.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.0) sel (8|M0)               r123.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L120688:
        join (8|M0)                          L120808                                
L120704:
        add (8|M0)               acc0.0<1>:f   r123.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r19.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L120808:
        join (8|M0)                          L120824                                
L120824:
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   62:w               {Compacted}
(f0.1)  cmp (8|M0)    (lt)f0.1   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L122680                  L122680                
L120880:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($4,$13)                
        sync.allrd                           ($0,$1,$2,$3,$5,$6,$7,$8,$9,$10,$12,$14,$15)                
        add (8|M0)               r3.0<1>:f     r103.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r18.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r122.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r122.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L121064                  L121064                
L121032:
        mov (8|M0)               r122.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L121064                  L122560                
L121064:
        join (8|M0)                          L122560                                
L121080:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r122.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L122560                  L122560                
L121112:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r122.0<1;1,0>:f  0x3EACB527:f          
(f1.0)  goto (8|M0)                          L121800                  L121800                
L121144:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r122.0<1;1,0>:f  0x41987E0C:f           {A@7}
(f0.1)  goto (8|M0)                          L121240                  L121240                
L121176:
        cmp (8|M0)    (gt)f0.1   null<1>:f     r122.0<1;1,0>:f   0.0:f               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f0.1)  sel (8|M0)               r122.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L121240                  L122560                
L121240:
        join (8|M0)                          L121800                                
L121256:
        mul (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$5}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
(f0.0)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f1.1   null<1>:d     r10.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f0.0   null<1>:d     r9.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud             
(f1.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        or (8|M0)     (ne)f1.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@2}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {@1,$14}
(W)     not (1|M0)               f0.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r122.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L121800                  L122560                
L121800:
        join (8|M0)                          L122560                                
L121816:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r122.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r122.0<1;1,0>:f   r122.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f1.1   null<1>:f     r122.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r122.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f1.0   null<1>:f     r122.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r122.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f1.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$6}
        add (8|M0)               acc1.0<1>:f   r122.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$7}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$10}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$3}
(~f1.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$10.dst}
(~f1.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$3.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f1.1   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
(f1.1)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f1.0   null<1>:d     r12.0<1;1,0>:d    0:w               {I@1}
        and (8|M0)    (eq)f1.1   null<1>:d     r6.0<1;1,0>:d     8388607:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud             
(f1.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f1.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        or (8|M0)     (ne)f1.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@2}
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@2}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {@1,$4}
(W)     not (1|M0)               f1.1<1>:uw    f1.0<0;1,0>:uw                   {Compacted}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$4.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(f1.1)  cmp (8|M0)    (eq)f1.1   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f1.1) sel (8|M0)               r122.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L122560:
        join (8|M0)                          L122680                                
L122576:
        add (8|M0)               acc0.0<1>:f   r122.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r18.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L122680:
        join (8|M0)                          L122696                                
L122696:
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r107.0<1;1,0>:ud  0x10D0:uw             
(W)     add (1|M0)               r16.6<1>:d    r106.0<0;1,0>:d   63:w               {Compacted}
(f1.0)  cmp (8|M0)    (lt)f1.0   null<1>:ud    r16.6<0;1,0>:ud   r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L124560                  L124560                
L122752:
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r2       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        sync.allwr                           ($1,$4)                
        sync.allrd                           ($0,$2,$3,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r3.0<1>:f     r104.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted,$11.src}
        mul (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,F@1}
        mul (8|M0)               acc2.0<1>:f   r3.0<1;1,0>:f     7.978846e-01:f              
        mad (8|M0)               r7.0<1>:f     r16.4<0;0>:f      acc1.0<1;0>:f     r16.5<0>:f      
        mul (8|M0)               r17.0<1>:f    r3.0<1;1,0>:f     0.5:f               {Compacted}
        mul (8|M0)               r121.0<1>:f   acc2.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted,F@2}
        cmp (8|M0)    (eq)f0.0   null<1>:f     r121.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted,F@1}
(f0.0)  goto (8|M0)                          L122936                  L122936                
L122904:
        mov (8|M0)               r121.0<1>:f   qnan(0x3FFFFF):f                              
        goto (8|M0)                          L122936                  L124440                
L122936:
        join (8|M0)                          L124440                                
L122952:
        cmp (8|M0)    (lt)f1.1   null<1>:f     (abs)r121.0<1;1,0>:f  9.227935e-04:f           {F@1}
(f1.1)  goto (8|M0)                          L124440                  L124440                
L122984:
        cmp (8|M0)    (lt)f1.0   null<1>:f     (abs)r121.0<1;1,0>:f  0x3EACB527:f           {A@6}
(f1.0)  goto (8|M0)                          L123680                  L123680                
L123016:
        cmp (8|M0)    (lt)f0.1   null<1>:f     (abs)r121.0<1;1,0>:f  0x41987E0C:f          
(f0.1)  goto (8|M0)                          L123112                  L123112                
L123048:
        cmp (8|M0)    (gt)f1.0   null<1>:f     r121.0<1;1,0>:f   0.0:f               {I@2}
(W)     mov (1|M0)               r2.0<1>:ud    0x3F800000:ud                             
(f1.0)  sel (8|M0)               r121.0<1>:f   r2.0<0;1,0>:f     -1.0:f               {I@1}
        goto (8|M0)                          L123112                  L124440                
L123112:
        join (8|M0)                          L123680                                
L123128:
        mul (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   2.0:f               {Compacted,F@1}
(W)     mov (1|M0)               r5.6<1>:ud    0x4F800000:ud                             
        mad (8|M0)               acc1.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r106.3<0>:f     
        cmp (8|M0)    (lt)f0.0   null<1>:f     acc0.0<1;1,0>:f   -105.0:f              
        rndd (8|M0)              acc1.0<1>:f   acc1.0<1;1,0>:f                 
        cmp (8|M0)    (gt)f1.1   null<1>:f     acc0.0<1;1,0>:f   105.0:f              
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     acc1.0<1;0>:f     r106.4<0>:f     
        add (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   0.0:f               {Compacted}
        mad (8|M0)               r7.0<1>:f     acc0.0<1;0>:f     acc1.0<1;0>:f     r106.5<0>:f     
        math.exp (8|M0)          r3.0<1>:f     r15.0<1;1,0>:f                   {@2,$15}
        mad (8|M0)               acc0.0<1>:f   r106.6<0;0>:f     r7.0<1;0>:f       r106.7<0>:f      {F@1}
        mul (8|M0)               r8.0<1>:f     r7.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.0<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        mad (8|M0)               acc0.0<1>:f   r16.1<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.2<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      acc0.0<1;0>:f     r7.0<1>:f        {Compacted}
        mad (8|M0)               acc0.0<1>:f   r7.0<1;0>:f       acc0.0<1;0>:f     r8.0<1>:f        {Compacted,F@5}
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
(f0.0)  mov (8|M0)               r3.0<1>:ud    0x0:ud                              {F@1}
(f1.1)  mov (8|M0)               r3.0<1>:ud    0x7F800000:ud                             
        add (8|M0)               r9.0<1>:f     r3.0<1;1,0>:f     1.0:f               {Compacted,I@1}
        add (8|M0)               acc0.0<1>:f   r3.0<1;1,0>:f     -1.0:f               {Compacted}
        and (8|M0)    (eq)f0.1   r10.0<1>:d    r9.0<1;1,0>:d     2139095040:d               {F@2}
        cmp (8|M0)    (ge)f1.0   null<1>:ud    r10.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.1)  sel (8|M0)               r7.0<1>:f     r5.6<0;1,0>:f     1.0:f              
        cmp (8|M0)    (eq)f0.1   null<1>:d     r10.0<1;1,0>:d    0:w               {F@1}
(f1.0)  mov (8|M0)               r7.0<1>:ud    0x2F800000:ud                             
        and (8|M0)    (eq)f1.0   null<1>:d     r9.0<1;1,0>:d     8388607:d              
(f0.1)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r4.0<1>:f     r9.0<1;1,0>:f     r7.0<1;1,0>:f    {Compacted,I@3}
(f1.0)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r4.0<1>:f     r4.0<1;1,0>:f                    {$1}
        or (8|M0)     (ne)f0.1   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc1.0<1>:f   r4.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(W)     not (1|M0)               f0.1<1>:uw    f0.1<0;1,0>:uw                   {Compacted}
(f0.1)  cmp (8|M0)    (eq)f0.1   null<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {I@1}
(~f0.1) sel (8|M0)               r121.0<1>:f   acc1.0<1;1,0>:f   1.0:f              
        goto (8|M0)                          L123680                  L124440                
L123680:
        join (8|M0)                          L124440                                
L123696:
        mad (8|M0)               acc0.0<1>:f   r16.3<0;0>:f      (abs)r121.0<1;0>:f  r106.3<0>:f    {F@1}
        mul (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   r121.0<1;1,0>:f  {Compacted}
        rndd (8|M0)              acc0.0<1>:f   acc0.0<1;1,0>:f                 
        cmp (8|M0)    (ge)f0.1   null<1>:f     r121.0<1;1,0>:f   0.0:f              
        mad (8|M0)               acc2.0<1>:f   (abs)r121.0<1;0>:f  acc0.0<1;0>:f   r106.4<0>:f     
        cmp (8|M0)    (le)f0.0   null<1>:f     r121.0<1;1,0>:f   0.0:f              
        mad (8|M0)               r9.0<1>:f     acc2.0<1;0>:f     acc0.0<1;0>:f     r106.5<0>:f     
        mul (8|M0)               r3.0<1>:f     r121.0<1;1,0>:f   acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   r106.6<0;0>:f     r9.0<1;0>:f       r106.7<0>:f      {F@2}
(W)     mov (1|M0)               r5.6<1>:ud    0xC0000000:ud                             
        mad (8|M0)               acc3.0<1>:f   r16.0<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,F@3}
        mad (8|M0)               acc3.0<1>:f   r16.1<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.1)  sel (8|M0)               r6.0<1>:f     r5.6<0;1,0>:f     2.0:f               {I@1}
        mad (8|M0)               acc3.0<1>:f   r16.2<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        mul (8|M0)               r2.0<1>:f     acc1.0<1;1,0>:f   8.333334e-03:f              
        mad (8|M0)               acc3.0<1>:f   r16.3<0;0>:f      acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
(f0.0)  sel (8|M0)               acc1.0<1>:f   r5.6<0;1,0>:f     2.0:f              
        mul (8|M0)               acc3.0<1>:f   r9.0<1;1,0>:f     acc3.0<1;1,0>:f 
        add (8|M0)               r6.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {F@6}
        mad (8|M0)               acc2.0<1>:f   r2.0<1;0>:f       r3.0<1;0>:f       r106.2<0>:f      {Compacted,F@5}
        add (8|M0)               r11.0<1>:f    acc1.0<1;1,0>:f   acc0.0<1;1,0>:f 
        mad (8|M0)               acc0.0<1>:f   r9.0<1;0>:f       acc3.0<1;0>:f     r9.0<1>:f        {Compacted}
        math.exp (8|M0)          r8.0<1>:f     r6.0<1;1,0>:f                    {@4,$2}
        add (8|M0)               acc1.0<1>:f   r121.0<1;1,0>:f   acc2.0<1;1,0>:f 
        add (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   1.0:f               {Compacted}
        math.exp (8|M0)          r3.0<1>:f     r11.0<1;1,0>:f                   {@4,$4}
        mul (8|M0)               r8.0<1>:f     r8.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        math.inv (8|M0)          r10.0<1>:f    r8.0<1;1,0>:f                    {@2,$9}
(W)     mov (1|M0)               r13.0<1>:ud   0x4F800000:ud                             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r9.0<1>:f     r3.0<1;1,0>:f                    {$11}
(~f0.1) mov (8|M0)               r8.0<1>:ud    r10.0<1;1,0>:ud                  {$9.dst}
(~f0.0) mov (8|M0)               r3.0<1>:ud    r9.0<1;1,0>:ud                   {$11.dst}
(W)     mov (1|M0)               r2.0<1>:uw    0x1:uw                             
        add (8|M0)               acc0.0<1>:f   r8.0<1;1,0>:f     r3.0<1;1,0>:f    {Compacted,A@2}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   2.0:f               {Compacted}
        and (8|M0)    (eq)f0.0   r12.0<1>:d    r6.0<1;1,0>:d     2139095040:d               {F@1}
        cmp (8|M0)    (ge)f0.1   null<1>:ud    r12.0<1;1,0>:ud   0x64000000:ud              {I@1}
(f0.0)  sel (8|M0)               r10.0<1>:f    r13.0<0;1,0>:f    1.0:f              
        cmp (8|M0)    (eq)f0.0   null<1>:d     r12.0<1;1,0>:d    0:w               {Compacted,F@1}
(f0.1)  mov (8|M0)               r10.0<1>:ud   0x2F800000:ud                             
        and (8|M0)    (eq)f0.1   null<1>:d     r6.0<1;1,0>:d     8388607:d              
(f0.0)  sel (8|M0)               r3.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        mul (8|M0)               r7.0<1>:f     r6.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,I@3}
(f0.1)  sel (8|M0)               r8.0<1>:uw    r2.0<0;1,0>:uw    0x0:uw             
        sync.nop                             null                             {Compacted,F@1}
        math.inv (8|M0)          r7.0<1>:f     r7.0<1;1,0>:f                    {$12}
        or (8|M0)     (ne)f0.0   null<1>:uw    r3.0<1;1,0>:uw    r8.0<1;1,0>:uw   {I@1}
        mul (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     acc1.0<1;1,0>:f  {$12.dst}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r10.0<1;1,0>:f   {Compacted}
(W)     not (1|M0)               f0.0<1>:uw    f0.0<0;1,0>:uw                   {Compacted}
(f0.0)  cmp (8|M0)    (eq)f0.0   null<1>:f     acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {I@1}
(~f0.0) sel (8|M0)               r121.0<1>:f   acc0.0<1;1,0>:f   1.0:f              
L124440:
        join (8|M0)                          L124560                                
L124456:
        add (8|M0)               acc0.0<1>:f   r121.0<1;1,0>:f   1.0:f               {Compacted,F@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mul (8|M0)               r2.0<1>:f     r17.0<1;1,0>:f    acc0.0<1;1,0>:f 
        mad (8|M0)               r3.0<1>:d     r117.0<1;0>:d     r16.6<0;0>:d      8608:w              
        mov (8|M0)               r4.0<1>:hf    r2.0<1;1,0>:f                    {F@1}
        mov (8|M0)               r6.0<1>:ud    r4.0<1;1,0>:uw                   {F@1}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000B04           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d16u32.a32.bss[a0.0]
L124560:
        join (8|M0)                          L124576                                
L124576:
        sync.nop null {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L124600:
(W)     mov (16|M0)              null<1>:ud    0x98068BB8:ud                             
(W)     mov (16|M0)              null<1>:ud    0x5FE8ED86:ud                             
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
