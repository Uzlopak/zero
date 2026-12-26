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
// Chunks go last to first: chunk = 26 - y, so that Q (chunk 0) is written last and is still in the L2 when vl_rope_interleave reads it first.
// A y past 26 gives a negative chunk, which the unsigned check below still rejects. r105.2, the barrier id, stays.
(W)     add (1|M0)               r105.6<1>:d   -r105.6<0;1,0>:d  26:w                  {I@1}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// Rows first inside passes of 32 row blocks: x counts blocks in a pass, y the channel chunks, z the passes. Grid {32, 27, passes}.
(W)     shl (1|M0)               r106.1<1>:d   r105.7<0;1,0>:d   5:w               {A@1}
(W)     add (1|M0)               r106.1<1>:d   r106.1<0;1,0>:d   r105.1<0;1,0>:d   {I@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
(W)     shl (1|M0)               r2.0<1>:d     r105.6<0;1,0>:d   7:w               {Compacted,$0.dst}
(W)     shl (1|M0)               r2.1<1>:d     r105.8<0;1,0>:ub  3:w              
(W)     shl (1|M0)               r106.0<1>:d   r106.1<0;1,0>:d   6:w               {Compacted,I@4}
        mov (8|M0)               r4.0<1>:d     r3.0<1;1,0>:w                    {I@4}
        shr (8|M0)               r3.0<1>:ud    r1.0<1;1,0>:uw    3:w
        sync.nop                             null                             {Compacted,$2.dst}
(W)     mov (1|M0)               a0.0<1>:ud    r5.3<0;1,0>:d                    {A@1}
(W)     add (1|M0)               r5.5<1>:d     r5.0<0;1,0>:d     -1:w               {Compacted}
// Groups past the last row, or past the last channel chunk under another grid, leave before any other load or barrier.
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r106.0<0;1,0>:ud  r5.5<0;1,0>:ud   {I@1}
(W&f1.0) jmpi                                 L14096
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r105.6<0;1,0>:ud  0x1A:uw           {I@1}
(W&f1.0) jmpi                                 L14096
        add3 (8|M0)              r107.0<1>:d   r2.0<0;0>:d       r2.1<0;0>:d       r4.0<1>:d        {I@4}
        or (8|M0)                r3.0<1>:d     r3.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@4}
        add (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw    256:w              
        add (8|M0)               r2.0<1>:d     r1.0<1;1,0>:uw    128:w              
        shl (8|M0)               r6.0<1>:d     r107.0<1;1,0>:d   2:w               {Compacted,I@4}
        sel (8|M0)    (lt)f0.0   r113.0<1>:ud  r3.0<1;1,0>:ud    r5.5<0;1,0>:ud   {Compacted,I@4}
        add (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw    384:w              
        send.ugm (8|M0)          r116     r6      null:0  a0.0        0x22100500           {ExBSO,A@3,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        shl (8|M0)               r114.0<1>:d   r4.0<1;1,0>:d     2:w               {Compacted}
// Wait for all four row offsets before deriving the 16-row SLM stripes.
        sync.nop null {I@1}
        shr (8|M0)               r6.0<1>:ud    r2.0<1;1,0>:ud    3:w               {$3.src}
        shr (8|M0)               r8.0<1>:ud    r3.0<1;1,0>:ud    3:w
        shr (8|M0)               r4.0<1>:ud    r7.0<1;1,0>:ud    3:w
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@3}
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
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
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
        shl (8|M0)               r110.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r119.0<1>:d   r3.0<1;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r111.0<1>:ud  r6.0<1;1,0>:ud    r5.5<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r120.0<1>:ud  r8.0<1;1,0>:ud    r5.5<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r109.0<1>:ud  r4.0<1;1,0>:ud    r5.5<0;1,0>:ud   {Compacted}
(W)     mov (1|M0)               r5.5<1>:d     0:w                              
// Each SIMD8 subgroup stages four rows. Lane j reads word j (halves 2j and
// 2j+1). The clamped row indices are constant across the entire K loop.
        sync.allwr null
        sync.nop null {A@1}
        mad (8|M0) r113.0<1>:d r114.0<1;0>:d r113.0<1;0>:d 2304:w {A@1}
        mad (8|M0) r111.0<1>:d r114.0<1;0>:d r111.0<1;0>:d 2304:w
        mad (8|M0) r109.0<1>:d r114.0<1;0>:d r109.0<1;0>:d 2304:w
        mad (8|M0) r120.0<1>:d r114.0<1;0>:d r120.0<1;0>:d 2304:w
        mul (8|M0) r115.0<1>:d r107.0<1;1,0>:d 2304:w
(W)     mov (2|M0) a0.0<1>:ud r5.1<1;1,0>:ud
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
L1376:
// f0.0: there is a next block to ask for. The last one must not read past the buffers.
// A@1: the counter and the pointers were written just before the jump or the label.
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.5<0;1,0>:ud  0x47:uw   {A@1}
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
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.allrd null
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.5<0;1,0>:ud    0x47:uw             
(~f1.1) goto (8|M0)                          L4240                  L4240                
L4208:
(W)     add (1|M0)               r5.5<1>:d     r5.5<0;1,0>:d     1:w              
(W)     jmpi                                 L1376                                
L4240:
        join (8|M0)                          L4256                                
L4256:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.0<0;1,0>:ud  r5.0<0;1,0>:ud  
(~f0.0) goto (8|M0)                          L4424                  L4424                
L4288:
(W)     mul (1|M0)               acc0.0<1>:d   r106.1<0;1,0>:d   0x6000:uw             
        sync.allrd                           ($13,$14,$15)                
(W)     mach (1|M0)              r3.0<1>:d     r106.1<0;1,0>:d   221184:d               {$12.src}
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:d   r3.0<0;1,0>:d     r107.0<1;1,0>:d  {I@2}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.nop                             null                             {Compacted,$7.src}
        add (8|M0)               r2.0<1>:f     r41.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r4.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r4      r2:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4424:
        join (8|M0)                          L4440                                
L4440:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L4592                  L4592                
L4480:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($2,$7)                
        add (8|M0)               r2.0<1>:f     r42.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.allrd                           ($13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4592:
        join (8|M0)                          L4608                                
L4608:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L4760                  L4760                
L4648:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$2,$7)                
        add (8|M0)               r2.0<1>:f     r43.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.allrd                           ($13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4760:
        join (8|M0)                          L4776                                
L4776:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L4928                  L4928                
L4816:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$7)                
        add (8|M0)               r2.0<1>:f     r44.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.allrd                           ($13,$14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$12.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4928:
        join (8|M0)                          L4944                                
L4944:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5096                  L5096                
L4984:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$7,$12)                
        add (8|M0)               r2.0<1>:f     r45.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.allrd                           ($14,$15)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$13.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5096:
        join (8|M0)                          L5112                                
L5112:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L5256                  L5256                
L5152:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$7,$12,$13)                
        add (8|M0)               r2.0<1>:f     r46.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5256:
        join (8|M0)                          L5272                                
L5272:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5416                  L5416                
L5312:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$7,$12,$13)                
        add (8|M0)               r2.0<1>:f     r47.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$14.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5416:
        join (8|M0)                          L5432                                
L5432:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L5568                  L5568                
L5472:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        sync.allrd                           ($0,$1,$2,$7,$12,$13,$14)                
        add (8|M0)               r2.0<1>:f     r48.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$15.src}
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5568:
        join (8|M0)                          L5584                                
L5584:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5720                  L5720                
L5624:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$6,$7,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r49.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5720:
        join (8|M0)                          L5736                                
L5736:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   9:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L5872                  L5872                
L5776:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$6,$7,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r50.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5872:
        join (8|M0)                          L5888                                
L5888:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   10:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6024                  L6024                
L5928:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$6,$7,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r51.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6024:
        join (8|M0)                          L6040                                
L6040:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   11:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6176                  L6176                
L6080:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$6,$7,$8,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r52.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6176:
        join (8|M0)                          L6192                                
L6192:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   12:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6328                  L6328                
L6232:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$6,$7,$8,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r53.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6328:
        join (8|M0)                          L6344                                
L6344:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   13:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L6480                  L6480                
L6384:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$8,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r54.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6480:
        join (8|M0)                          L6496                                
L6496:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   14:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L6632                  L6632                
L6536:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r55.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6632:
        join (8|M0)                          L6648                                
L6648:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   15:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6784                  L6784                
L6688:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        sync.allrd                           ($0,$1,$2,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r56.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6784:
        join (8|M0)                          L6800                                
L6800:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6936                  L6936                
L6840:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r57.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6936:
        join (8|M0)                          L6952                                
L6952:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   17:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7088                  L7088                
L6992:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r58.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7088:
        join (8|M0)                          L7104                                
L7104:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   18:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7240                  L7240                
L7144:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r59.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7240:
        join (8|M0)                          L7256                                
L7256:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   19:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L7392                  L7392                
L7296:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r60.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7392:
        join (8|M0)                          L7408                                
L7408:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   20:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L7544                  L7544                
L7448:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r61.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7544:
        join (8|M0)                          L7560                                
L7560:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   21:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7696                  L7696                
L7600:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r62.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7696:
        join (8|M0)                          L7712                                
L7712:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   22:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7848                  L7848                
L7752:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r63.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7848:
        join (8|M0)                          L7864                                
L7864:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   23:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8000                  L8000                
L7904:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r64.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8000:
        join (8|M0)                          L8016                                
L8016:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   24:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8152                  L8152                
L8056:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r65.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8152:
        join (8|M0)                          L8168                                
L8168:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   25:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L8304                  L8304                
L8208:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r66.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8304:
        join (8|M0)                          L8320                                
L8320:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   26:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8456                  L8456                
L8360:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r67.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8456:
        join (8|M0)                          L8472                                
L8472:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   27:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8608                  L8608                
L8512:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r68.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8608:
        join (8|M0)                          L8624                                
L8624:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   28:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8760                  L8760                
L8664:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r69.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8760:
        join (8|M0)                          L8776                                
L8776:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   29:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L8912                  L8912                
L8816:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r70.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8912:
        join (8|M0)                          L8928                                
L8928:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   30:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9064                  L9064                
L8968:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r71.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9064:
        join (8|M0)                          L9080                                
L9080:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   31:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9216                  L9216                
L9120:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r72.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9216:
        join (8|M0)                          L9232                                
L9232:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   32:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9368                  L9368                
L9272:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r73.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9368:
        join (8|M0)                          L9384                                
L9384:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   33:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9520                  L9520                
L9424:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r74.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9520:
        join (8|M0)                          L9536                                
L9536:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   34:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9672                  L9672                
L9576:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r75.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9672:
        join (8|M0)                          L9688                                
L9688:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   35:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9824                  L9824                
L9728:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r76.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9824:
        join (8|M0)                          L9840                                
L9840:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   36:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9976                  L9976                
L9880:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r77.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9976:
        join (8|M0)                          L9992                                
L9992:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   37:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10128                  L10128                
L10032:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r78.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10128:
        join (8|M0)                          L10144                                
L10144:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   38:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10280                  L10280                
L10184:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r79.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10280:
        join (8|M0)                          L10296                                
L10296:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   39:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10432                  L10432                
L10336:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r80.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10432:
        join (8|M0)                          L10448                                
L10448:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   40:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10584                  L10584                
L10488:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r81.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10584:
        join (8|M0)                          L10600                                
L10600:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   41:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10736                  L10736                
L10640:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r82.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10736:
        join (8|M0)                          L10752                                
L10752:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   42:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10888                  L10888                
L10792:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r83.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10888:
        join (8|M0)                          L10904                                
L10904:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   43:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11040                  L11040                
L10944:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r84.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11040:
        join (8|M0)                          L11056                                
L11056:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   44:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L11192                  L11192                
L11096:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r85.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11192:
        join (8|M0)                          L11208                                
L11208:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   45:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11344                  L11344                
L11248:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r86.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11344:
        join (8|M0)                          L11360                                
L11360:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   46:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11496                  L11496                
L11400:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r87.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11496:
        join (8|M0)                          L11512                                
L11512:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   47:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11648                  L11648                
L11552:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        sync.allrd                           ($0,$1,$2,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r88.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11648:
        join (8|M0)                          L11664                                
L11664:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   48:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L11800                  L11800                
L11704:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r89.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11800:
        join (8|M0)                          L11816                                
L11816:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   49:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11952                  L11952                
L11856:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r90.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11952:
        join (8|M0)                          L11968                                
L11968:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   50:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12104                  L12104                
L12008:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r91.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12104:
        join (8|M0)                          L12120                                
L12120:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   51:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12256                  L12256                
L12160:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r92.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12256:
        join (8|M0)                          L12272                                
L12272:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   52:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12408                  L12408                
L12312:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r93.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12408:
        join (8|M0)                          L12424                                
L12424:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   53:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12560                  L12560                
L12464:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r94.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12560:
        join (8|M0)                          L12576                                
L12576:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   54:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12712                  L12712                
L12616:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r95.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12712:
        join (8|M0)                          L12728                                
L12728:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   55:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12864                  L12864                
L12768:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12864:
        join (8|M0)                          L12880                                
L12880:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   56:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13016                  L13016                
L12920:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r97.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13016:
        join (8|M0)                          L13032                                
L13032:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   57:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13168                  L13168                
L13072:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r98.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13168:
        join (8|M0)                          L13184                                
L13184:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   58:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13320                  L13320                
L13224:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r99.0<1;1,0>:f    r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13320:
        join (8|M0)                          L13336                                
L13336:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   59:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13472                  L13472                
L13376:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13472:
        join (8|M0)                          L13488                                
L13488:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   60:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13624                  L13624                
L13528:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r101.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13624:
        join (8|M0)                          L13640                                
L13640:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   61:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13776                  L13776                
L13680:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r102.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13776:
        join (8|M0)                          L13792                                
L13792:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   62:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13928                  L13928                
L13832:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r103.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13928:
        join (8|M0)                          L13944                                
L13944:
(W)     add (1|M0)               r5.1<1>:d     r106.0<0;1,0>:d   63:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r5.1<0;1,0>:ud    r5.0<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14080                  L14080                
L13984:
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r5.1<0;0>:d       3456:w              
(W)     mov (1|M0)               a0.0<1>:ud    r5.4<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        sync.allrd                           ($0,$1,$2,$4,$5,$6,$7,$8,$9,$10,$12,$13,$14,$15)                
        add (8|M0)               r2.0<1>:f     r104.0<1;1,0>:f   r116.0<1;1,0>:f  {Compacted,$3.dst}
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w              
        send.ugm (8|M0)          null     r3      r2:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14080:
        join (8|M0)                          L14096                                
L14096:
        sync.nop null {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L14120:
(W)     mov (16|M0)              null<1>:ud    0x68CDB027:ud                             
(W)     mov (16|M0)              null<1>:ud    0x6EDF6592:ud                             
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
