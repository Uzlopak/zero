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
// Rows first inside passes of 32 row blocks: x counts blocks in a pass, y the channel chunks, z the passes. Grid {32, 9, passes}.
(W)     shl (1|M0)               r106.1<1>:d   r105.7<0;1,0>:d   5:w               {A@1}
(W)     add (1|M0)               r106.1<1>:d   r106.1<0;1,0>:d   r105.1<0;1,0>:d   {I@1}
        mov (8|M0)               r3.0<1>:w     0x76543210:v                               {$1.dst}
        shr (8|M0)               r6.0<1>:ud    r1.0<1;1,0>:uw    3:w               {$0.dst}
(W)     shl (1|M0)               r106.0<1>:d   r106.1<0;1,0>:d   6:w               {Compacted,I@3}
(W)     shl (1|M0)               r2.0<1>:d     r105.6<0;1,0>:d   7:w               {Compacted}
(W)     shl (1|M0)               r2.1<1>:d     r105.8<0;1,0>:ub  3:w              
(W)     add (1|M0)               r5.0<1>:d     r5.2<0;1,0>:d     -1:w               {Compacted,$2.dst}
// Groups past the last row, or past the last channel chunk under another grid, leave before any other load or barrier.
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r106.0<0;1,0>:ud  r5.0<0;1,0>:ud   {I@1}
(W&f1.0) jmpi                                 L19416
(W)     cmp (1|M0)    (gt)f1.0   null<1>:ud    r105.6<0;1,0>:ud  0x8:uw            {I@1}
(W&f1.0) jmpi                                 L19416
        mov (8|M0)               r4.0<1>:d     r3.0<1;1,0>:w                    {I@6}
        or (8|M0)                r6.0<1>:d     r6.0<1;1,0>:d     r106.0<0;1,0>:d  {Compacted,I@5}
        add (8|M0)               r7.0<1>:d     r1.0<1;1,0>:uw    256:w              
        add3 (8|M0)              r107.0<1>:d   r2.0<0;0>:d       r2.1<0;0>:d       r4.0<1>:d        {I@3}
        sel (8|M0)    (lt)f0.0   r113.0<1>:ud  r6.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted,I@3}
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
        mov (8|M0)               r94.0<1>:ud   0x0:ud                             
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
(W)     mov (1|M0)               r106.3<1>:d   0:w                              
        shl (8|M0)               r108.0<1>:d   r7.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r110.0<1>:d   r2.0<1;1,0>:d     2:w               {Compacted}
        shl (8|M0)               r116.0<1>:d   r6.0<1;1,0>:d     2:w               {Compacted}
        sel (8|M0)    (lt)f0.0   r111.0<1>:ud  r3.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r117.0<1>:ud  r8.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
        sel (8|M0)    (lt)f0.0   r109.0<1>:ud  r4.0<1;1,0>:ud    r5.0<0;1,0>:ud   {Compacted}
// Each SIMD8 subgroup stages four rows. Lane j reads word j (halves 2j and
// 2j+1). The clamped row indices are constant across the entire K loop.
        sync.allwr null
        sync.nop null {A@1}
        mad (8|M0) r113.0<1>:d r114.0<1;0>:d r113.0<1;0>:d 8608:w {A@1}
        mad (8|M0) r111.0<1>:d r114.0<1;0>:d r111.0<1;0>:d 8608:w
        mad (8|M0) r109.0<1>:d r114.0<1;0>:d r109.0<1;0>:d 8608:w
        mad (8|M0) r117.0<1>:d r114.0<1;0>:d r117.0<1;0>:d 8608:w
        mul (8|M0) r115.0<1>:d r107.0<1;1,0>:d 8608:w
(W)     mov (2|M0) a0.0<1>:ud r5.3<1;1,0>:ud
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
        send.ugm (8|M0) r21 r117 null:0 a0.0 0x22100500 {ExBSO,$3}
        send.ugm (8|M0) r6 r115 null:0 a0.1 0x22804500 {ExBSO,$4}
        add (8|M0) r113.0<1>:d r113.0<1;1,0>:d 32:w {$0.src}
        add (8|M0) r111.0<1>:d r111.0<1;1,0>:d 32:w {$1.src}
        add (8|M0) r109.0<1>:d r109.0<1;1,0>:d 32:w {$2.src}
        add (8|M0) r117.0<1>:d r117.0<1;1,0>:d 32:w {$3.src}
        add (8|M0) r115.0<1>:d r115.0<1;1,0>:d 32:w {$4.src}
L1344:
// f0.0: there is a next block to ask for. The last one must not read past the buffers.
// A@1: the counter and the pointers were written just before the jump or the label.
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.3<0;1,0>:ud  0x10C:uw   {A@1}
        sync.allwr ($0,$1,$2,$3)
        send.slm (8|M0) null r112 r18:1 0x0 0x02000504 {$0}
        send.slm (8|M0) null r110 r19:1 0x0 0x02000504 {$1}
        send.slm (8|M0) null r108 r20:1 0x0 0x02000504 {$2}
        send.slm (8|M0) null r116 r21:1 0x0 0x02000504 {$3}
        sync.allrd ($0,$1,$2,$3)
// The next block's activations travel while this block is multiplied.
(f0.0)  send.ugm (8|M0) r18 r113 null:0 a0.0 0x22100500 {ExBSO,$0}
(f0.0)  send.ugm (8|M0) r19 r111 null:0 a0.0 0x22100500 {ExBSO,$1}
(f0.0)  send.ugm (8|M0) r20 r109 null:0 a0.0 0x22100500 {ExBSO,$2}
(f0.0)  send.ugm (8|M0) r21 r117 null:0 a0.0 0x22100500 {ExBSO,$3}
        add (8|M0) r113.0<1>:d r113.0<1;1,0>:d 32:w {$0.src}
        add (8|M0) r111.0<1>:d r111.0<1;1,0>:d 32:w {$1.src}
        add (8|M0) r109.0<1>:d r109.0<1;1,0>:d 32:w {$2.src}
        add (8|M0) r117.0<1>:d r117.0<1;1,0>:d 32:w {$3.src}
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
(W)     send.gtwy (1|M0)         null     r2      null:0  0x0            0x02000004           {A@2,$5} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        sync.allrd null
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.3<0;1,0>:ud  0x10C:uw             
(~f1.1) goto (8|M0)                          L4192                  L4192                
L4168:
(W)     add (1|M0)               r106.3<1>:d   r106.3<0;1,0>:d   1:w               {Compacted}
(W)     jmpi                                 L1344                                
L4192:
        join (8|M0)                          L4208                                
L4208:
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.0<0;1,0>:ud  r5.2<0;1,0>:ud  
        shl (8|M0)               r118.0<1>:d   r107.0<1;1,0>:d   2:w               {Compacted}
(~f0.0) goto (8|M0)                          L4464                  L4464                
L4248:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
(W)     mul (1|M0)               acc0.0<1>:d   r106.1<0;1,0>:d   0x2000:uw             
(W)     mach (1|M0)              r2.0<1>:d     r106.1<0;1,0>:d   73728:d               {$5.src}
        send.ugm (8|M0)          r4       r118    null:0  a0.0        0x22100500           {ExBSO,A@5,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
        add (8|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r107.0<1;1,0>:d  {I@1}
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.allrd                           ($12,$13,$14)                
        shl (8|M0)               r3.0<1>:d     acc0.0<1;1,0>:d   2:w               {$11.src}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r7       r3      null:0  a0.0        0x22100500           {ExBSO,A@1,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r41.0<1;1,0>:f    r4.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r6.0<1>:f     r7.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        send.ugm (8|M0)          null     r3      r6:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4464:
        join (8|M0)                          L4480                                
L4480:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   1:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L4704                  L4704                
L4520:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$13,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r42.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4704:
        join (8|M0)                          L4720                                
L4720:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   2:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L4952                  L4952                
L4760:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.nop                             null                             {Compacted,$15.src}
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$13,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r43.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L4952:
        join (8|M0)                          L4968                                
L4968:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   3:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L5208                  L5208                
L5008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($1,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$13,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r44.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5208:
        join (8|M0)                          L5224                                
L5224:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   4:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L5464                  L5464                
L5264:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($1,$2,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$13,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r45.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5464:
        join (8|M0)                          L5480                                
L5480:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   5:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L5720                  L5720                
L5520:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($1,$2,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r46.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5720:
        join (8|M0)                          L5736                                
L5736:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   6:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L5976                  L5976                
L5776:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($1,$2,$10,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r47.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L5976:
        join (8|M0)                          L5992                                
L5992:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   7:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L6232                  L6232                
L6032:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($1,$2,$3,$10,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   r48.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$6.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6232:
        join (8|M0)                          L6248                                
L6248:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   8:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L6488                  L6488                
L6288:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$10,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($11,$12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r49.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6488:
        join (8|M0)                          L6504                                
L6504:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   9:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L6744                  L6744                
L6544:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$10,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r50.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L6744:
        join (8|M0)                          L6760                                
L6760:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   10:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7000                  L7000                
L6800:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$10,$11,$13,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.allrd                           ($12,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r51.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7000:
        join (8|M0)                          L7016                                
L7016:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   11:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L7248                  L7248                
L7056:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$10,$11,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r52.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7248:
        join (8|M0)                          L7264                                
L7264:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   12:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L7488                  L7488                
L7304:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$8,$10,$11,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r53.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7488:
        join (8|M0)                          L7504                                
L7504:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   13:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L7736                  L7736                
L7544:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$8,$10,$11,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r54.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7736:
        join (8|M0)                          L7752                                
L7752:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   14:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L7984                  L7984                
L7792:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$8,$10,$11,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        sync.nop                             null                             {Compacted,$12.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r55.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L7984:
        join (8|M0)                          L8000                                
L8000:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   15:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L8224                  L8224                
L8040:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$6,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r56.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$4.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8224:
        join (8|M0)                          L8240                                
L8240:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   16:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L8464                  L8464                
L8280:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r57.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8464:
        join (8|M0)                          L8480                                
L8480:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   17:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L8704                  L8704                
L8520:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   r58.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8704:
        join (8|M0)                          L8720                                
L8720:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   18:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L8936                  L8936                
L8760:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r59.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L8936:
        join (8|M0)                          L8952                                
L8952:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   19:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L9168                  L9168                
L8992:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r60.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9168:
        join (8|M0)                          L9184                                
L9184:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   20:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L9400                  L9400                
L9224:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r61.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9400:
        join (8|M0)                          L9416                                
L9416:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   21:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L9632                  L9632                
L9456:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r62.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9632:
        join (8|M0)                          L9648                                
L9648:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   22:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L9864                  L9864                
L9688:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r63.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L9864:
        join (8|M0)                          L9880                                
L9880:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   23:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L10104                  L10104                
L9920:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   r64.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$3.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10104:
        join (8|M0)                          L10120                                
L10120:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   24:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L10336                  L10336                
L10160:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r65.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10336:
        join (8|M0)                          L10352                                
L10352:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   25:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L10568                  L10568                
L10392:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r66.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10568:
        join (8|M0)                          L10584                                
L10584:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   26:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L10800                  L10800                
L10624:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r67.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L10800:
        join (8|M0)                          L10816                                
L10816:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   27:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11024                  L11024                
L10856:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r68.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11024:
        join (8|M0)                          L11040                                
L11040:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   28:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L11256                  L11256                
L11080:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r69.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11256:
        join (8|M0)                          L11272                                
L11272:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   29:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L11488                  L11488                
L11312:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r70.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11488:
        join (8|M0)                          L11504                                
L11504:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   30:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L11720                  L11720                
L11544:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r71.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11720:
        join (8|M0)                          L11736                                
L11736:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   31:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L11952                  L11952                
L11776:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r72.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$10.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L11952:
        join (8|M0)                          L11968                                
L11968:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   32:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L12184                  L12184                
L12008:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r73.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12184:
        join (8|M0)                          L12200                                
L12200:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   33:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L12416                  L12416                
L12240:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   r74.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12416:
        join (8|M0)                          L12432                                
L12432:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   34:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L12648                  L12648                
L12472:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r75.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12648:
        join (8|M0)                          L12664                                
L12664:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   35:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L12880                  L12880                
L12704:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r76.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L12880:
        join (8|M0)                          L12896                                
L12896:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   36:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L13112                  L13112                
L12936:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r77.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13112:
        join (8|M0)                          L13128                                
L13128:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   37:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L13344                  L13344                
L13168:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r78.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13344:
        join (8|M0)                          L13360                                
L13360:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   38:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L13568                  L13568                
L13400:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r79.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13568:
        join (8|M0)                          L13584                                
L13584:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   39:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L13808                  L13808                
L13624:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.dst}
        add (8|M0)               acc0.0<1>:f   r80.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$7.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L13808:
        join (8|M0)                          L13824                                
L13824:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   40:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L14040                  L14040                
L13864:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r81.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14040:
        join (8|M0)                          L14056                                
L14056:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   41:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L14272                  L14272                
L14096:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r82.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14272:
        join (8|M0)                          L14288                                
L14288:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   42:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L14504                  L14504                
L14328:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r83.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14504:
        join (8|M0)                          L14520                                
L14520:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   43:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L14736                  L14736                
L14560:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r84.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14736:
        join (8|M0)                          L14752                                
L14752:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   44:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L14968                  L14968                
L14792:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r85.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L14968:
        join (8|M0)                          L14984                                
L14984:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   45:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15200                  L15200                
L15024:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r86.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15200:
        join (8|M0)                          L15216                                
L15216:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   46:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L15432                  L15432                
L15256:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r87.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15432:
        join (8|M0)                          L15448                                
L15448:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   47:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L15664                  L15664                
L15488:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r88.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$8.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15664:
        join (8|M0)                          L15680                                
L15680:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   48:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L15896                  L15896                
L15720:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r89.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$10.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$7} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L15896:
        join (8|M0)                          L15912                                
L15912:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   49:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L16128                  L16128                
L15952:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$8.dst}
        add (8|M0)               acc0.0<1>:f   r90.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$3.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$9} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16128:
        join (8|M0)                          L16144                                
L16144:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   50:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L16360                  L16360                
L16184:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$5.dst}
        add (8|M0)               acc0.0<1>:f   r91.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$0.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$15} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16360:
        join (8|M0)                          L16376                                
L16376:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   51:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L16592                  L16592                
L16416:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$1.dst}
        add (8|M0)               acc0.0<1>:f   r92.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$11.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$2} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16592:
        join (8|M0)                          L16608                                
L16608:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   52:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L16824                  L16824                
L16648:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$12.dst}
        add (8|M0)               acc0.0<1>:f   r93.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$6.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$13} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L16824:
        join (8|M0)                          L16840                                
L16840:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   53:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L17056                  L17056                
L16880:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$14} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
        add (8|M0)               acc0.0<1>:f   r94.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$14.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$10} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17056:
        join (8|M0)                          L17072                                
L17072:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   54:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L17288                  L17288                
L17112:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$8} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$7.dst}
        add (8|M0)               acc0.0<1>:f   r95.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$8.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$3} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17288:
        join (8|M0)                          L17304                                
L17304:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   55:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L17520                  L17520                
L17344:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$5} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        add (8|M0)               acc0.0<1>:f   r96.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$5.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$0} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17520:
        join (8|M0)                          L17536                                
L17536:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   56:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L17752                  L17752                
L17576:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$1} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$15.dst}
        add (8|M0)               acc0.0<1>:f   r97.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$1.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$11} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17752:
        join (8|M0)                          L17768                                
L17768:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   57:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L17984                  L17984                
L17808:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$12} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        add (8|M0)               acc0.0<1>:f   r98.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$12.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$6} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L17984:
        join (8|M0)                          L18000                                
L18000:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   58:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L18216                  L18216                
L18040:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$13.dst}
        add (8|M0)               acc0.0<1>:f   r99.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$4.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$14} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18216:
        join (8|M0)                          L18232                                
L18232:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   59:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L18448                  L18448                
L18272:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$10} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$7} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$10.dst}
        add (8|M0)               acc0.0<1>:f   r100.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$7.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$8} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18448:
        join (8|M0)                          L18464                                
L18464:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   60:w               {Compacted}
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f0.0) goto (8|M0)                          L18680                  L18680                
L18504:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$9} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$3.dst}
        add (8|M0)               acc0.0<1>:f   r101.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$9.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18680:
        join (8|M0)                          L18696                                
L18696:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   61:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L18912                  L18912                
L18736:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$0} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$15} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        add (8|M0)               acc0.0<1>:f   r102.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$15.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$1} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L18912:
        join (8|M0)                          L18928                                
L18928:
(W)     add (1|M0)               r106.1<1>:d   r106.0<0;1,0>:d   62:w               {Compacted}
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r106.1<0;1,0>:ud  r5.2<0;1,0>:ud   {I@1}
(~f1.0) goto (8|M0)                          L19144                  L19144                
L18968:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r106.1<0;0>:d     1152:w              
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w               {$5.src}
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$11} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$2} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$11.dst}
        add (8|M0)               acc0.0<1>:f   r103.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$2.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$12} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19144:
        join (8|M0)                          L19160                                
L19160:
        sync.allrd                           ($0,$1,$2,$3,$4,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15)                
(W)     add (1|M0)               r2.0<1>:d     r106.0<0;1,0>:d   63:w               {Compacted,$5.src}
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r2.0<0;1,0>:ud    r5.2<0;1,0>:ud   {I@1}
(~f0.1) goto (8|M0)                          L19400                  L19400                
L19216:
(W)     mov (1|M0)               a0.0<1>:ud    r5.5<0;1,0>:d                    {A@1}
        mad (8|M0)               acc0.0<1>:d   r107.0<1;0>:d     r2.0<0;0>:d       1152:w              
        shl (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   2:w              
        sync.allrd                           ($11,$12,$13,$14)                
        send.ugm (8|M0)          r3       r118    null:0  a0.0        0x22100500           {ExBSO,$6} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.6<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$9.src}
        send.ugm (8|M0)          r6       r2      null:0  a0.0        0x22100500           {ExBSO,A@2,$13} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$6.dst}
        add (8|M0)               acc0.0<1>:f   r104.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted,$9.dst}
        add (8|M0)               r4.0<1>:f     r6.0<1;1,0>:f     acc0.0<1;1,0>:f  {$13.dst}
        send.ugm (8|M0)          null     r2      r4:1    a0.0        0x22000504           {ExBSO,A@1,$4} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
L19400:
        join (8|M0)                          L19416                                
L19416:
        sync.nop null {A@1}
(W)     mov (8|M0)               r127.0<1>:f   r105.0<1;1,0>:f                  {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L19440:
(W)     mov (16|M0)              null<1>:ud    0xB167CBE5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x9F1D1BA7:ud                             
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
