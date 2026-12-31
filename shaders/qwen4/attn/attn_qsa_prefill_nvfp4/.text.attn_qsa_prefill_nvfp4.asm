L0:
(W)     mov (8|M0)               r255.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r255.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r255.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x60:ud              {I@2}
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
(W)     add (1|M0)               r255.2<1>:ud  r255.2<0;1,0>:ud  0x40:uw              {$2.src}
(W)     send.dc0 (8|M0)          r7       r255    null:0  0x0            0x021842FD           {A@1,$3} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        sync.allwr ($3)
// attn_qsa_prefill_nvfp4: sparse attention of a prompt slice, from query to gated Q16 tiles. A group is one token and one key head.
// Pass 1: a thread scores whole chunks of 64 selected keys for four of the eight heads and stores their softmax weights.
// Pass 2: all peaks are known; a thread adds up sixteen of the 256 channels of all heads. No partial sum reaches memory.
// The order of additions is that of attn_qsa_nvfp4 + attn_merge_q16_compact with 32 runs: over 2,048 keys a run holds two chunks.
// At most 2,051 keys a token (33 chunks). Both threads of a pair hold the same chunks, so they jump alike.
// r8: thread, half, token, chunks, two chunks a run, keys, pair of chunks, chunk
// r9: next chunk, its keys, keys of this chunk, -, -, loop, two scratch words
// r10: query bytes, gate bytes, weights bytes, cells bytes, bytes a position, key head offset, + 8 thread, from codes to scales
// SLM: 128 bytes a chunk: decay before it, peak, total of its run (-inf and 0 while the run goes on), eight heads each; 8,192: maxima
        sync.allwr null
(W) shr (1|M0) r8.0<1>:ud r1.0<0;1,0>:uw 3:w {A@1}
(W) and (1|M0) r8.1<1>:ud r8.0<0;1,0>:ud 1:w {I@1}
(W) mov (1|M0) r8.2<1>:ud r2.6<0;1,0>:ud
(W) mul (1|M0) r10.3<1>:d r2.6<0;1,0>:d r5.12<0;1,0>:uw
(W) shl (1|M0) r10.3<1>:d r10.3<0;1,0>:d 2:w {I@1}
(W) mov (1|M0) r12.0<1>:d r10.3<0;1,0>:d {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud
(W) send.ugm (1|M0) r13 r12 null:0 a0.0 0x22108500 {ExBSO,A@1,$0}
(W) add (1|M0) r10.3<1>:d r10.3<0;1,0>:d 4:w
(W) mul (1|M0) r9.6<1>:d r2.6<0;1,0>:d r5.14<0;1,0>:uw
(W) add (1|M0) r9.6<1>:d r9.6<0;1,0>:d r2.1<0;1,0>:d {I@1}
(W) shl (1|M0) r9.7<1>:d r9.6<0;1,0>:d 1:w {I@1}
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d r8.1<0;1,0>:d {I@1}
(W) shl (1|M0) r10.0<1>:d r9.7<0;1,0>:d 12:w {I@1}
(W) shl (1|M0) r10.1<1>:d r9.6<0;1,0>:d 14:w
(W) shl (1|M0) r9.7<1>:d r8.0<0;1,0>:d 6:w
(W) add3 (1|M0) r10.1<1>:d r10.1<0;0>:d r9.7<0;0>:d 1024:w {I@1}
(W) mul (1|M0) r10.2<1>:d r9.6<0;1,0>:d 0x8400:uw
(W) shl (1|M0) r10.2<1>:d r10.2<0;1,0>:d 1:w {I@1}
(W) mul (1|M0) r10.4<1>:d r5.7<0;1,0>:d 144:w
(W) mul (1|M0) r10.5<1>:d r2.1<0;1,0>:d 144:w
(W) shl (1|M0) r9.7<1>:d r8.0<0;1,0>:d 3:w
(W) add (1|M0) r10.6<1>:d r10.5<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) add3 (1|M0) r10.7<1>:d r8.0<0;0>:d -r9.7<0;0>:d 128:w
(W) mov (1|M0) r8.5<1>:d r13.0<0;1,0>:d {$0.dst}
(W) add (1|M0) r8.3<1>:d r8.5<0;1,0>:d 63:w {I@1}
(W) shr (1|M0) r8.3<1>:ud r8.3<0;1,0>:ud 6:w {I@1}
(W) shr (1|M0) r8.4<1>:ud r8.3<0;1,0>:ud 5:w {I@1}
(W) and (1|M0) r9.7<1>:ud r8.3<0;1,0>:ud 31:w
(W) sel (1|M0) (lt)f0.0 r8.4<1>:ud r8.4<0;1,0>:ud r9.7<0;1,0>:ud {I@1}
(W) mov (8|M0) r244.0<1>:w 0x76543210:v
(W) mov (8|M0) r244.0<1>:ud r244.0<1;1,0>:uw {I@1}
(W) shl (8|M0) r244.0<1>:ud r244.0<1;1,0>:ud 7:w {I@1}
(W) add (8|M0) r245.0<1>:ud r244.0<1;1,0>:ud 16:w {I@1}
(W) add (16|M0) r246.0<1>:ud r244.0<1;1,0>:ud 32:w {I@1}
(W) add (16|M0) r248.0<1>:ud r244.0<1;1,0>:ud 64:w
(W) add (16|M0) r250.0<1>:ud r244.0<1;1,0>:ud 96:w
// The query of four heads, r64-r191.
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:ud
(W) add (16|M0) r236.0<1>:d r244.0<1;1,0>:d r10.0<0;1,0>:d
(W) add (16|M0) r238.0<1>:d r246.0<1;1,0>:d r10.0<0;1,0>:d {I@5}
(W) add (16|M0) r240.0<1>:d r248.0<1;1,0>:d r10.0<0;1,0>:d {I@5}
(W) add (16|M0) r242.0<1>:d r250.0<1;1,0>:d r10.0<0;1,0>:d {I@5}
(W) send.ugm (16|M0) r64 r236 null:0 a0.0 0x24803500 {ExBSO,A@1,$0}
(W) send.ugm (16|M0) r72 r238 null:0 a0.0 0x24803500 {ExBSO,A@1,$1}
(W) send.ugm (16|M0) r80 r240 null:0 a0.0 0x24803500 {ExBSO,A@1,$2}
(W) send.ugm (16|M0) r88 r242 null:0 a0.0 0x24803500 {ExBSO,A@1,$3}
        sync.allrd ($0,$1,$2,$3)
(W) add (16|M0) r236.0<1>:d r236.0<1;1,0>:d 1024:w {A@1}
(W) add (16|M0) r238.0<1>:d r238.0<1;1,0>:d 1024:w
(W) add (16|M0) r240.0<1>:d r240.0<1;1,0>:d 1024:w
(W) add (16|M0) r242.0<1>:d r242.0<1;1,0>:d 1024:w
(W) send.ugm (16|M0) r96 r236 null:0 a0.0 0x24803500 {ExBSO,A@1,$4}
(W) send.ugm (16|M0) r104 r238 null:0 a0.0 0x24803500 {ExBSO,A@1,$5}
(W) send.ugm (16|M0) r112 r240 null:0 a0.0 0x24803500 {ExBSO,A@1,$6}
(W) send.ugm (16|M0) r120 r242 null:0 a0.0 0x24803500 {ExBSO,A@1,$7}
        sync.allrd ($4,$5,$6,$7)
(W) add (16|M0) r236.0<1>:d r236.0<1;1,0>:d 1024:w {A@1}
(W) add (16|M0) r238.0<1>:d r238.0<1;1,0>:d 1024:w
(W) add (16|M0) r240.0<1>:d r240.0<1;1,0>:d 1024:w
(W) add (16|M0) r242.0<1>:d r242.0<1;1,0>:d 1024:w
(W) send.ugm (16|M0) r128 r236 null:0 a0.0 0x24803500 {ExBSO,A@1,$8}
(W) send.ugm (16|M0) r136 r238 null:0 a0.0 0x24803500 {ExBSO,A@1,$9}
(W) send.ugm (16|M0) r144 r240 null:0 a0.0 0x24803500 {ExBSO,A@1,$10}
(W) send.ugm (16|M0) r152 r242 null:0 a0.0 0x24803500 {ExBSO,A@1,$11}
        sync.allrd ($8,$9,$10,$11)
(W) add (16|M0) r236.0<1>:d r236.0<1;1,0>:d 1024:w {A@1}
(W) add (16|M0) r238.0<1>:d r238.0<1;1,0>:d 1024:w
(W) add (16|M0) r240.0<1>:d r240.0<1;1,0>:d 1024:w
(W) add (16|M0) r242.0<1>:d r242.0<1;1,0>:d 1024:w
(W) send.ugm (16|M0) r160 r236 null:0 a0.0 0x24803500 {ExBSO,A@1,$12}
(W) send.ugm (16|M0) r168 r238 null:0 a0.0 0x24803500 {ExBSO,A@1,$13}
(W) send.ugm (16|M0) r176 r240 null:0 a0.0 0x24803500 {ExBSO,A@1,$14}
(W) send.ugm (16|M0) r184 r242 null:0 a0.0 0x24803500 {ExBSO,A@1,$15}
        sync.allwr null
        sync.allrd null
// The query times 2^8, as the key values are 2^8 too small: the same products, exactly.
(W) mul (16|M0) r64.0<1>:f r64.0<1;1,0>:f 256.0:f {A@1}
(W) mul (16|M0) r66.0<1>:f r66.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r68.0<1>:f r68.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r70.0<1>:f r70.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r72.0<1>:f r72.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r74.0<1>:f r74.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r76.0<1>:f r76.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r78.0<1>:f r78.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r80.0<1>:f r80.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r82.0<1>:f r82.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r84.0<1>:f r84.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r86.0<1>:f r86.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r88.0<1>:f r88.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r90.0<1>:f r90.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r92.0<1>:f r92.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r94.0<1>:f r94.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r96.0<1>:f r96.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r98.0<1>:f r98.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r100.0<1>:f r100.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r102.0<1>:f r102.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r104.0<1>:f r104.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r106.0<1>:f r106.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r108.0<1>:f r108.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r110.0<1>:f r110.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r112.0<1>:f r112.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r114.0<1>:f r114.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r116.0<1>:f r116.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r118.0<1>:f r118.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r120.0<1>:f r120.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r122.0<1>:f r122.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r124.0<1>:f r124.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r126.0<1>:f r126.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r128.0<1>:f r128.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r130.0<1>:f r130.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r132.0<1>:f r132.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r134.0<1>:f r134.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r136.0<1>:f r136.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r138.0<1>:f r138.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r140.0<1>:f r140.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r142.0<1>:f r142.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r144.0<1>:f r144.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r146.0<1>:f r146.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r148.0<1>:f r148.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r150.0<1>:f r150.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r152.0<1>:f r152.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r154.0<1>:f r154.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r156.0<1>:f r156.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r158.0<1>:f r158.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r160.0<1>:f r160.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r162.0<1>:f r162.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r164.0<1>:f r164.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r166.0<1>:f r166.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r168.0<1>:f r168.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r170.0<1>:f r170.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r172.0<1>:f r172.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r174.0<1>:f r174.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r176.0<1>:f r176.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r178.0<1>:f r178.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r180.0<1>:f r180.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r182.0<1>:f r182.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r184.0<1>:f r184.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r186.0<1>:f r186.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r188.0<1>:f r188.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r190.0<1>:f r190.0<1;1,0>:f 256.0:f
(W) shr (1|M0) r8.6<1>:ud r8.0<0;1,0>:ud 1:w {A@1}
// Chunks 2 p and 2 p + 1 for p = thread / 2 and every eighth one after it.
LPair:
(W) shl (1|M0) r8.7<1>:ud r8.6<0;1,0>:ud 1:w {A@1}
(W) cmp (1|M0) (ge)f0.0 null<1>:ud r8.7<0;1,0>:ud r8.3<0;1,0>:ud {A@1}
(W&f0.0) jmpi LScored
LRunStart:
(W) mov (4|M0) r11.0<1>:ud 0xFF800000:ud {A@1}
(W) mov (4|M0) r11.4<1>:ud 0x0:ud {A@1}
LChunk:
        sync.allwr null
        sync.allrd null
(W) shl (1|M0) r9.6<1>:d r8.7<0;1,0>:d 6:w {A@1}
(W) add (1|M0) r9.2<1>:d r8.5<0;1,0>:d -r9.6<0;1,0>:d {I@1}
(W) sel (1|M0) (lt)f0.0 r9.2<1>:d r9.2<0;1,0>:d 64:w {I@1}
// The chunk's positions, r240-r247. Chunk 32 has three at most, and the row of cells ends there.
(W) shl (1|M0) r9.6<1>:d r8.7<0;1,0>:d 8:w
(W) add (1|M0) r12.0<1>:d r10.3<0;1,0>:d r9.6<0;1,0>:d {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud
(W) cmp (1|M0) (eq)f0.0 null<1>:d r8.7<0;1,0>:d 32:w {A@1}
(W&f0.0) jmpi LTailCells
(W) send.ugm (1|M0) r240 r12 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) jmpi LCells
LTailCells:
(W) send.ugm (1|M0) r240 r12 null:0 a0.0 0x2210A500 {ExBSO,A@1,$0}
LCells:
        sync.allwr ($0)
        sync.allrd ($0)
(W) mul (1|M0) r9.6<1>:d r240.0<0;1,0>:d r10.8<0;1,0>:uw {A@1}
(W) add (1|M0) r12.0<1>:d r9.6<0;1,0>:d r10.5<0;1,0>:d {I@1}
(W) add (1|M0) r3.0<1>:d r12.0<0;1,0>:d 128:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.4<0;1,0>:ud
(W) send.ugm (1|M0) r248 r12 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W) send.ugm (1|M0) r252 r3 null:0 a0.0 0x2210B500 {ExBSO,A@1,$3}
// Keys past the visible ones keep the coefficient -inf, whose weight is 0.
(W) mov (16|M0) r16.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r18.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r20.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r22.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r24.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r26.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r28.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r30.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r32.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r34.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r36.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r38.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r40.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r42.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r44.0<1>:ud 0xFF800000:ud
(W) mov (16|M0) r46.0<1>:ud 0xFF800000:ud
// a0.4-a0.7 point at the coefficient of the current key, one a head.
(W) mov (1|M0) a0.4<1>:uw 512:uw
(W) mov (1|M0) a0.5<1>:uw 768:uw
(W) mov (1|M0) a0.6<1>:uw 1024:uw
(W) mov (1|M0) a0.7<1>:uw 1280:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LKey:
        sync.allwr ($2,$3)
// The word at 8 l + j holds the four codes of lane l, group j. Two groups a register.
(W) mov (4|M0) r233.0<1>:uw r248.0<8;1,0>:uw
(W) mov (4|M0) r233.4<1>:uw r250.0<8;1,0>:uw
(W) mov (4|M0) r233.8<1>:uw r248.1<8;1,0>:uw
(W) mov (4|M0) r233.12<1>:uw r250.1<8;1,0>:uw
(W) mov (4|M0) r234.0<1>:uw r248.2<8;1,0>:uw
(W) mov (4|M0) r234.4<1>:uw r250.2<8;1,0>:uw
(W) mov (4|M0) r234.8<1>:uw r248.3<8;1,0>:uw
(W) mov (4|M0) r234.12<1>:uw r250.3<8;1,0>:uw
(W) mov (4|M0) r235.0<1>:uw r248.4<8;1,0>:uw
(W) mov (4|M0) r235.4<1>:uw r250.4<8;1,0>:uw
(W) mov (4|M0) r235.8<1>:uw r248.5<8;1,0>:uw
(W) mov (4|M0) r235.12<1>:uw r250.5<8;1,0>:uw
(W) mov (4|M0) r236.0<1>:uw r248.6<8;1,0>:uw
(W) mov (4|M0) r236.4<1>:uw r250.6<8;1,0>:uw
(W) mov (4|M0) r236.8<1>:uw r248.7<8;1,0>:uw
(W) mov (4|M0) r236.12<1>:uw r250.7<8;1,0>:uw
// Scale 2 l + j / 4: the byte is an FP16 value 2^8 too small; 127 is NaN.
(W) mov (16|M0) r237.0<1>:uw r252.0<0;8,2>:ub
(W) mov (16|M0) r238.0<1>:uw r252.1<0;8,2>:ub
// Ask for the next row before unpacking this one (after the last one, the last row again).
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) add (1|M0) r9.6<1>:d r9.2<0;1,0>:d -1:w {A@1}
(W) sel (1|M0) (lt)f0.0 r9.6<1>:d r9.5<0;1,0>:d r9.6<0;1,0>:d {I@1}
(W) shl (1|M0) r9.6<1>:d r9.6<0;1,0>:d 2:w {I@1}
(W) add (1|M0) a0.8<1>:uw r9.12<0;1,0>:uw 7680:uw {I@1}
(W) mul (1|M0) r9.6<1>:d r[a0.8]<0;1,0>:d r10.8<0;1,0>:uw {A@1}
        sync.allrd ($2,$3)
(W) add (1|M0) r12.0<1>:d r9.6<0;1,0>:d r10.5<0;1,0>:d {A@1}
(W) add (1|M0) r3.0<1>:d r12.0<0;1,0>:d 128:w {I@1}
(W) send.ugm (1|M0) r248 r12 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W) send.ugm (1|M0) r252 r3 null:0 a0.0 0x2210B500 {ExBSO,A@1,$3}
        sync.nop null {A@1}
(W) shl (16|M0) r237.0<1>:uw r237.0<1;1,0>:uw 7:w {I@2}
(W) shl (16|M0) r238.0<1>:uw r238.0<1;1,0>:uw 7:w {I@2}
(W) cmp (16|M0) (eq)f0.0 null<1>:uw r237.0<1;1,0>:uw 0x3F80:uw {I@2}
(W) cmp (16|M0) (eq)f1.0 null<1>:uw r238.0<1;1,0>:uw 0x3F80:uw {I@2}
// The scales are kept 2^14 times too large (at most 448 * 2^6), so that one multiply a code does; the key values come
// out 2^8 too small, which the query's factor of 2^8 makes up.
(W) mul (16|M0) r237.0<1>:hf r237.0<1;1,0>:hf 0x7400:hf {A@1}
(W) mul (16|M0) r238.0<1>:hf r238.0<1;1,0>:hf 0x7400:hf
(W&f0.0) mov (16|M0) r237.0<1>:uw 0x7FFF:uw {F@2}
(W&f1.0) mov (16|M0) r238.0<1>:uw 0x7FFF:uw {F@1}
// A code's three low bits go to bits 9-11, its sign to bit 15 (select, then mask): an FP16 value 2^14 too small. Codes 0-3 in turn.
(W) shl (16|M0) r48.0<1>:uw r233.0<1;1,0>:uw 9:w
(W) shl (16|M0) r49.0<1>:uw r233.0<1;1,0>:uw 5:w
(W) shl (16|M0) r50.0<1>:uw r233.0<1;1,0>:uw 1:w
(W) shr (16|M0) r51.0<1>:uw r233.0<1;1,0>:uw 3:w
(W) shl (16|M0) r239.0<1>:uw r233.0<1;1,0>:uw 12:w
(W) shl (16|M0) r228.0<1>:uw r233.0<1;1,0>:uw 8:w
(W) shl (16|M0) r229.0<1>:uw r233.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r48.0<1>:uw r48.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r49.0<1>:uw r49.0<1;0>:uw r228.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r50.0<1>:uw r50.0<1;0>:uw r229.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r51.0<1>:uw r51.0<1;0>:uw r233.0<1;0>:uw 0x8000:uw {I@7}
(W) and (16|M0) r48.0<1>:uw r48.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r49.0<1>:uw r49.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r50.0<1>:uw r50.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r51.0<1>:uw r51.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) shl (16|M0) r52.0<1>:uw r234.0<1;1,0>:uw 9:w
(W) shl (16|M0) r53.0<1>:uw r234.0<1;1,0>:uw 5:w
(W) shl (16|M0) r54.0<1>:uw r234.0<1;1,0>:uw 1:w
(W) shr (16|M0) r55.0<1>:uw r234.0<1;1,0>:uw 3:w
(W) shl (16|M0) r239.0<1>:uw r234.0<1;1,0>:uw 12:w
(W) shl (16|M0) r228.0<1>:uw r234.0<1;1,0>:uw 8:w
(W) shl (16|M0) r229.0<1>:uw r234.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r52.0<1>:uw r52.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r53.0<1>:uw r53.0<1;0>:uw r228.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r54.0<1>:uw r54.0<1;0>:uw r229.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r55.0<1>:uw r55.0<1;0>:uw r234.0<1;0>:uw 0x8000:uw {I@7}
(W) and (16|M0) r52.0<1>:uw r52.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r53.0<1>:uw r53.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r54.0<1>:uw r54.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r55.0<1>:uw r55.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) shl (16|M0) r56.0<1>:uw r235.0<1;1,0>:uw 9:w
(W) shl (16|M0) r57.0<1>:uw r235.0<1;1,0>:uw 5:w
(W) shl (16|M0) r58.0<1>:uw r235.0<1;1,0>:uw 1:w
(W) shr (16|M0) r59.0<1>:uw r235.0<1;1,0>:uw 3:w
(W) shl (16|M0) r239.0<1>:uw r235.0<1;1,0>:uw 12:w
(W) shl (16|M0) r228.0<1>:uw r235.0<1;1,0>:uw 8:w
(W) shl (16|M0) r229.0<1>:uw r235.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r56.0<1>:uw r56.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r57.0<1>:uw r57.0<1;0>:uw r228.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r58.0<1>:uw r58.0<1;0>:uw r229.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r59.0<1>:uw r59.0<1;0>:uw r235.0<1;0>:uw 0x8000:uw {I@7}
(W) and (16|M0) r56.0<1>:uw r56.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r57.0<1>:uw r57.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r58.0<1>:uw r58.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r59.0<1>:uw r59.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) shl (16|M0) r60.0<1>:uw r236.0<1;1,0>:uw 9:w
(W) shl (16|M0) r61.0<1>:uw r236.0<1;1,0>:uw 5:w
(W) shl (16|M0) r62.0<1>:uw r236.0<1;1,0>:uw 1:w
(W) shr (16|M0) r63.0<1>:uw r236.0<1;1,0>:uw 3:w
(W) shl (16|M0) r239.0<1>:uw r236.0<1;1,0>:uw 12:w
(W) shl (16|M0) r228.0<1>:uw r236.0<1;1,0>:uw 8:w
(W) shl (16|M0) r229.0<1>:uw r236.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r60.0<1>:uw r60.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r61.0<1>:uw r61.0<1;0>:uw r228.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r62.0<1>:uw r62.0<1;0>:uw r229.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r63.0<1>:uw r63.0<1;0>:uw r236.0<1;0>:uw 0x8000:uw {I@7}
(W) and (16|M0) r60.0<1>:uw r60.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r61.0<1>:uw r61.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r62.0<1>:uw r62.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) and (16|M0) r63.0<1>:uw r63.0<1;1,0>:uw 0x8E00:uw {I@4}
(W) mul (16|M0) r48.0<1>:hf r48.0<1;1,0>:hf r237.0<1;1,0>:hf {A@1}
(W) mul (16|M0) r49.0<1>:hf r49.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r50.0<1>:hf r50.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r51.0<1>:hf r51.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r52.0<1>:hf r52.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r53.0<1>:hf r53.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r54.0<1>:hf r54.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r55.0<1>:hf r55.0<1;1,0>:hf r237.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r56.0<1>:hf r56.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r57.0<1>:hf r57.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r58.0<1>:hf r58.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r59.0<1>:hf r59.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r60.0<1>:hf r60.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r61.0<1>:hf r61.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r62.0<1>:hf r62.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mul (16|M0) r63.0<1>:hf r63.0<1;1,0>:hf r238.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r196.0<1>:f r48.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r198.0<1>:f r49.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r200.0<1>:f r50.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r202.0<1>:f r51.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r204.0<1>:f r52.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r206.0<1>:f r53.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r208.0<1>:f r54.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r210.0<1>:f r55.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r212.0<1>:f r56.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r214.0<1>:f r57.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r216.0<1>:f r58.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r218.0<1>:f r59.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r220.0<1>:f r60.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r222.0<1>:f r61.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r224.0<1>:f r62.0<1;1,0>:hf {F@7}
(W) mov (16|M0) r226.0<1>:f r63.0<1;1,0>:hf {F@7}
// score += dot(key group j, query group j), each dot from component 3 down to 0. Groups 0 and 1.
(W) mul (8|M0) acc0.0<1>:f r70.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc1.0<1>:f r102.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc2.0<1>:f r134.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc3.0<1>:f r166.0<1;1,0>:f r202.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc4.0<1>:f r71.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc5.0<1>:f r103.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc6.0<1>:f r135.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc7.0<1>:f r167.0<1;1,0>:f r203.0<1;1,0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r68.0<1;0>:f r200.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r100.0<1;0>:f r200.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r132.0<1;0>:f r200.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r164.0<1;0>:f r200.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r69.0<1;0>:f r201.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r101.0<1;0>:f r201.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r133.0<1;0>:f r201.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r165.0<1;0>:f r201.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r66.0<1;0>:f r198.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r98.0<1;0>:f r198.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r130.0<1;0>:f r198.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r162.0<1;0>:f r198.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r67.0<1;0>:f r199.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r99.0<1;0>:f r199.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r131.0<1;0>:f r199.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r163.0<1;0>:f r199.0<1>:f {F@7}
(W) mad (8|M0) r192.0<1>:f acc0.0<1;0>:f r64.0<1;0>:f r196.0<1>:f {F@7}
(W) mad (8|M0) r193.0<1>:f acc1.0<1;0>:f r96.0<1;0>:f r196.0<1>:f {F@7}
(W) mad (8|M0) r194.0<1>:f acc2.0<1;0>:f r128.0<1;0>:f r196.0<1>:f {F@7}
(W) mad (8|M0) r195.0<1>:f acc3.0<1;0>:f r160.0<1;0>:f r196.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r65.0<1;0>:f r197.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r97.0<1;0>:f r197.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r129.0<1;0>:f r197.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r161.0<1;0>:f r197.0<1>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc4.0<1;1,0>:f {F@4}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc5.0<1;1,0>:f {F@4}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc6.0<1;1,0>:f {F@4}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc7.0<1;1,0>:f {F@4}
// Groups 2 and 3.
(W) mul (8|M0) acc0.0<1>:f r78.0<1;1,0>:f r210.0<1;1,0>:f
(W) mul (8|M0) acc1.0<1>:f r110.0<1;1,0>:f r210.0<1;1,0>:f
(W) mul (8|M0) acc2.0<1>:f r142.0<1;1,0>:f r210.0<1;1,0>:f
(W) mul (8|M0) acc3.0<1>:f r174.0<1;1,0>:f r210.0<1;1,0>:f
(W) mul (8|M0) acc4.0<1>:f r79.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc5.0<1>:f r111.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc6.0<1>:f r143.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc7.0<1>:f r175.0<1;1,0>:f r211.0<1;1,0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r76.0<1;0>:f r208.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r108.0<1;0>:f r208.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r140.0<1;0>:f r208.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r172.0<1;0>:f r208.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r77.0<1;0>:f r209.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r109.0<1;0>:f r209.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r141.0<1;0>:f r209.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r173.0<1;0>:f r209.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r74.0<1;0>:f r206.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r106.0<1;0>:f r206.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r138.0<1;0>:f r206.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r170.0<1;0>:f r206.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r75.0<1;0>:f r207.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r107.0<1;0>:f r207.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r139.0<1;0>:f r207.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r171.0<1;0>:f r207.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r72.0<1;0>:f r204.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r104.0<1;0>:f r204.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r136.0<1;0>:f r204.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r168.0<1;0>:f r204.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r73.0<1;0>:f r205.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r105.0<1;0>:f r205.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r137.0<1;0>:f r205.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r169.0<1;0>:f r205.0<1>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f {F@7}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f {F@7}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f {F@7}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc4.0<1;1,0>:f {F@4}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc5.0<1;1,0>:f {F@4}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc6.0<1;1,0>:f {F@4}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc7.0<1;1,0>:f {F@4}
// Groups 4 and 5.
(W) mul (8|M0) acc0.0<1>:f r86.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc1.0<1>:f r118.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc2.0<1>:f r150.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc3.0<1>:f r182.0<1;1,0>:f r218.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc4.0<1>:f r87.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc5.0<1>:f r119.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc6.0<1>:f r151.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc7.0<1>:f r183.0<1;1,0>:f r219.0<1;1,0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r84.0<1;0>:f r216.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r116.0<1;0>:f r216.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r148.0<1;0>:f r216.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r180.0<1;0>:f r216.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r85.0<1;0>:f r217.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r117.0<1;0>:f r217.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r149.0<1;0>:f r217.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r181.0<1;0>:f r217.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r82.0<1;0>:f r214.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r114.0<1;0>:f r214.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r146.0<1;0>:f r214.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r178.0<1;0>:f r214.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r83.0<1;0>:f r215.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r115.0<1;0>:f r215.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r147.0<1;0>:f r215.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r179.0<1;0>:f r215.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r80.0<1;0>:f r212.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r112.0<1;0>:f r212.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r144.0<1;0>:f r212.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r176.0<1;0>:f r212.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r81.0<1;0>:f r213.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r113.0<1;0>:f r213.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r145.0<1;0>:f r213.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r177.0<1;0>:f r213.0<1>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f {F@7}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f {F@7}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f {F@7}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc4.0<1;1,0>:f {F@4}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc5.0<1;1,0>:f {F@4}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc6.0<1;1,0>:f {F@4}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc7.0<1;1,0>:f {F@4}
// Groups 6 and 7.
(W) mul (8|M0) acc0.0<1>:f r94.0<1;1,0>:f r226.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc1.0<1>:f r126.0<1;1,0>:f r226.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc2.0<1>:f r158.0<1;1,0>:f r226.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc3.0<1>:f r190.0<1;1,0>:f r226.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc4.0<1>:f r95.0<1;1,0>:f r227.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc5.0<1>:f r127.0<1;1,0>:f r227.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc6.0<1>:f r159.0<1;1,0>:f r227.0<1;1,0>:f {F@7}
(W) mul (8|M0) acc7.0<1>:f r191.0<1;1,0>:f r227.0<1;1,0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r92.0<1;0>:f r224.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r124.0<1;0>:f r224.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r156.0<1;0>:f r224.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r188.0<1;0>:f r224.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r93.0<1;0>:f r225.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r125.0<1;0>:f r225.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r157.0<1;0>:f r225.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r189.0<1;0>:f r225.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r90.0<1;0>:f r222.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r122.0<1;0>:f r222.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r154.0<1;0>:f r222.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r186.0<1;0>:f r222.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r91.0<1;0>:f r223.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r123.0<1;0>:f r223.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r155.0<1;0>:f r223.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r187.0<1;0>:f r223.0<1>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r88.0<1;0>:f r220.0<1>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r120.0<1;0>:f r220.0<1>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r152.0<1;0>:f r220.0<1>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r184.0<1;0>:f r220.0<1>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r89.0<1;0>:f r221.0<1>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r121.0<1;0>:f r221.0<1>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r153.0<1;0>:f r221.0<1>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r185.0<1;0>:f r221.0<1>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc0.0<1;1,0>:f {F@7}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc1.0<1;1,0>:f {F@7}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc2.0<1;1,0>:f {F@7}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc3.0<1;1,0>:f {F@7}
(W) add (8|M0) r192.0<1>:f r192.0<1;1,0>:f acc4.0<1;1,0>:f {F@4}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f acc5.0<1;1,0>:f {F@4}
(W) add (8|M0) r194.0<1>:f r194.0<1;1,0>:f acc6.0<1;1,0>:f {F@4}
(W) add (8|M0) r195.0<1>:f r195.0<1;1,0>:f acc7.0<1;1,0>:f {F@4}
// The eight lanes add as (0-3) + (4-7), then halves of that, then the last two.
// An integer mov brings the upper half down: a float instruction reads a source at .4 or .2 from .0 when it writes to .0.
(W) mov (4|M0) r232.0<1>:ud r192.4<1;1,0>:ud {F@4}
(W) mov (4|M0) r233.0<1>:ud r193.4<1;1,0>:ud {F@3}
(W) mov (4|M0) r234.0<1>:ud r194.4<1;1,0>:ud {F@2}
(W) mov (4|M0) r235.0<1>:ud r195.4<1;1,0>:ud {F@1}
(W) add (4|M0) r228.0<1>:f r192.0<1;1,0>:f r232.0<1;1,0>:f {I@4}
(W) add (4|M0) r229.0<1>:f r193.0<1;1,0>:f r233.0<1;1,0>:f {I@3}
(W) add (4|M0) r230.0<1>:f r194.0<1;1,0>:f r234.0<1;1,0>:f {I@2}
(W) add (4|M0) r231.0<1>:f r195.0<1;1,0>:f r235.0<1;1,0>:f {I@1}
(W) mov (2|M0) r232.0<1>:ud r228.2<1;1,0>:ud {F@4}
(W) mov (2|M0) r233.0<1>:ud r229.2<1;1,0>:ud {F@3}
(W) mov (2|M0) r234.0<1>:ud r230.2<1;1,0>:ud {F@2}
(W) mov (2|M0) r235.0<1>:ud r231.2<1;1,0>:ud {F@1}
(W) add (2|M0) r228.0<1>:f r228.0<1;1,0>:f r232.0<1;1,0>:f {I@4}
(W) add (2|M0) r229.0<1>:f r229.0<1;1,0>:f r233.0<1;1,0>:f {I@3}
(W) add (2|M0) r230.0<1>:f r230.0<1;1,0>:f r234.0<1;1,0>:f {I@2}
(W) add (2|M0) r231.0<1>:f r231.0<1;1,0>:f r235.0<1;1,0>:f {I@1}
(W) add (1|M0) r[a0.4]<1>:f r228.0<0;1,0>:f r228.1<0;1,0>:f {F@4}
(W) add (1|M0) r[a0.5]<1>:f r229.0<0;1,0>:f r229.1<0;1,0>:f {F@4}
(W) add (1|M0) r[a0.6]<1>:f r230.0<0;1,0>:f r230.1<0;1,0>:f {F@4}
(W) add (1|M0) r[a0.7]<1>:f r231.0<0;1,0>:f r231.1<0;1,0>:f {F@4}
(W) add (4|M0) a0.4<1>:uw a0.4<1;1,0>:uw 4:uw {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r9.2<0;1,0>:d {A@1}
(W&f0.0) jmpi LKey
        sync.allwr null
        sync.allrd null
// Softmax, a head at a time: a0.4 its coefficients, a0.5 its running peak in r11 (total 16 bytes on), a0.6 its decay in r15.
(W) mov (1|M0) a0.4<1>:uw 512:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 352:uw
(W) mov (1|M0) a0.6<1>:uw 480:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LHead:
(W) mul (16|M0) r228.0<1>:f r[a0.4,0]<1;1,0>:f 0.0625:f {A@1}
(W) mul (16|M0) r230.0<1>:f r[a0.4,64]<1;1,0>:f 0.0625:f
(W) mul (16|M0) r232.0<1>:f r[a0.4,128]<1;1,0>:f 0.0625:f
(W) mul (16|M0) r234.0<1>:f r[a0.4,192]<1;1,0>:f 0.0625:f
(W) sel (16|M0) (ge)f0.0 r236.0<1>:f r228.0<1;1,0>:f r230.0<1;1,0>:f {F@3}
(W) sel (16|M0) (ge)f0.0 r238.0<1>:f r232.0<1;1,0>:f r234.0<1;1,0>:f {F@2}
(W) sel (8|M0) (ge)f0.0 r236.0<1>:f r236.0<1;1,0>:f r238.0<1;1,0>:f {F@1}
(W) sel (8|M0) (ge)f0.0 r240.0<1>:f r237.0<1;1,0>:f r239.0<1;1,0>:f {F@2}
(W) sel (8|M0) (ge)f0.0 r236.0<1>:f r236.0<1;1,0>:f r240.0<1;1,0>:f {F@1}
(W) mov (4|M0) r240.0<1>:ud r236.4<1;1,0>:ud {F@1}
(W) sel (4|M0) (ge)f0.0 r236.0<1>:f r236.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) mov (2|M0) r240.0<1>:ud r236.2<1;1,0>:ud {F@1}
(W) sel (2|M0) (ge)f0.0 r236.0<1>:f r236.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) sel (1|M0) (ge)f0.0 r236.0<1>:f r236.0<0;1,0>:f r236.1<0;1,0>:f {F@1}
// The run's peak so far, and exp of its distance to the new one.
(W) mov (1|M0) r241.0<1>:ud r[a0.5,0]<0;1,0>:ud {A@1}
(W) mov (1|M0) r242.0<1>:ud r[a0.5,16]<0;1,0>:ud {A@1}
(W) sel (1|M0) (ge)f0.0 r236.0<1>:f r241.0<0;1,0>:f r236.0<0;1,0>:f
(W) add (1|M0) r241.0<1>:f r241.0<0;1,0>:f -r236.0<0;1,0>:f {F@1}
(W) mul (1|M0) r241.0<1>:f r241.0<0;1,0>:f 0x3FB8AA3B:f {F@1}
(W) add (16|M0) r228.0<1>:f r228.0<1;1,0>:f -r236.0<0;1,0>:f {A@1}
(W) add (16|M0) r230.0<1>:f r230.0<1;1,0>:f -r236.0<0;1,0>:f
(W) add (16|M0) r232.0<1>:f r232.0<1;1,0>:f -r236.0<0;1,0>:f
(W) add (16|M0) r234.0<1>:f r234.0<1;1,0>:f -r236.0<0;1,0>:f
(W) mul (16|M0) r228.0<1>:f r228.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r230.0<1>:f r230.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r232.0<1>:f r232.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r234.0<1>:f r234.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
        sync.nop null {A@1}
(W) math.exp (1|M0) r241.0<1>:f r241.0<0;1,0>:f {$2}
(W) math.exp (8|M0) r228.0<1>:f r228.0<1;1,0>:f {$3}
(W) math.exp (8|M0) r229.0<1>:f r229.0<1;1,0>:f {$4}
(W) math.exp (8|M0) r230.0<1>:f r230.0<1;1,0>:f {$5}
(W) math.exp (8|M0) r231.0<1>:f r231.0<1;1,0>:f {$6}
(W) math.exp (8|M0) r232.0<1>:f r232.0<1;1,0>:f {$7}
(W) math.exp (8|M0) r233.0<1>:f r233.0<1;1,0>:f {$8}
(W) math.exp (8|M0) r234.0<1>:f r234.0<1;1,0>:f {$9}
(W) math.exp (8|M0) r235.0<1>:f r235.0<1;1,0>:f {$10}
        sync.allwr null
(W) add (8|M0) r239.0<1>:f r228.0<1;1,0>:f r229.0<1;1,0>:f
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r230.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r231.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r232.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r233.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r234.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r235.0<1;1,0>:f {F@1}
(W) mov (4|M0) r240.0<1>:ud r239.4<1;1,0>:ud {A@1}
(W) add (4|M0) r239.0<1>:f r239.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) mov (2|M0) r240.0<1>:ud r239.2<1;1,0>:ud {F@1}
(W) add (2|M0) r239.0<1>:f r239.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) add (1|M0) r239.0<1>:f r239.0<0;1,0>:f r239.1<0;1,0>:f {F@1}
(W) mad (1|M0) r239.0<1>:f r239.0<0;0>:f r241.0<0;0>:f r242.0<0>:f {F@1}
(W) mov (1|M0) r[a0.5,0]<1>:ud r236.0<0;1,0>:ud {A@1}
(W) mov (1|M0) r[a0.5,16]<1>:ud r239.0<0;1,0>:ud {A@1}
(W) mov (1|M0) r[a0.6]<1>:ud r241.0<0;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.4,0]<1>:ud r228.0<1;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.4,64]<1>:ud r230.0<1;1,0>:ud
(W) mov (16|M0) r[a0.4,128]<1>:ud r232.0<1;1,0>:ud
(W) mov (16|M0) r[a0.4,192]<1>:ud r234.0<1;1,0>:ud
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 256:uw
(W) add (1|M0) a0.5<1>:uw a0.5<0;1,0>:uw 4:uw {I@1}
(W) add (1|M0) a0.6<1>:uw a0.6<0;1,0>:uw 4:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 4:w {A@1}
(W&f0.0) jmpi LHead
// 4 x 64 weights: 2 KB a chunk, heads 4-7 in its second half.
(W) mov (1|M0) a0.0<1>:ud r6.7<0;1,0>:ud {A@1}
(W) shl (1|M0) r9.6<1>:d r8.7<0;1,0>:d 11:w
(W) shl (1|M0) r9.7<1>:d r8.1<0;1,0>:d 10:w
(W) add3 (1|M0) r228.0<1>:d r10.2<0;0>:d r9.6<0;0>:d r9.7<0>:d {I@1}
(W) add (1|M0) r229.0<1>:d r228.0<0;1,0>:d 256:w {I@1}
(W) add (1|M0) r230.0<1>:d r228.0<0;1,0>:d 512:w
(W) add (1|M0) r231.0<1>:d r228.0<0;1,0>:d 768:w
(W) send.ugm (1|M0) null r228 r16:8 a0.0 0x2200F504 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) null r229 r24:8 a0.0 0x2200F504 {ExBSO,$1}
(W) send.ugm (1|M0) null r230 r32:8 a0.0 0x2200F504 {ExBSO,$2}
(W) send.ugm (1|M0) null r231 r40:8 a0.0 0x2200F504 {ExBSO,$3}
// Does the run go on? Then its peak and total are not final: -inf and 0 make the chunk's factor 0.
(W) add (1|M0) r9.6<1>:d r8.7<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 r9.7<1>:d r9.6<0;1,0>:d r8.3<0;1,0>:d {I@1}
(W) bfn.0x80 (1|M0) r9.7<1>:ud r9.7<0;0>:ud r9.6<0;0>:ud r8.4<0>:ud {I@1}
(W) mov (4|M0) r232.0<1>:ud r11.0<1;1,0>:ud
(W) mov (4|M0) r233.0<1>:ud r11.4<1;1,0>:ud
(W) cmp (8|M0) (ne)f0.0 null<1>:d r9.7<0;1,0>:d 0:w {I@3}
(W&f0.0) mov (4|M0) r232.0<1>:ud 0xFF800000:ud {I@1}
(W&f0.0) mov (4|M0) r233.0<1>:ud 0x0:ud
(W) shl (1|M0) r9.6<1>:d r8.7<0;1,0>:d 7:w
(W) shl (1|M0) r9.7<1>:d r8.1<0;1,0>:d 4:w
(W) add (1|M0) r234.0<1>:d r9.6<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) add (1|M0) r235.0<1>:d r234.0<0;1,0>:d 32:w {I@1}
(W) add (1|M0) r236.0<1>:d r234.0<0;1,0>:d 64:w
(W) send.slm (1|M0) null r234 r15:1 0x0 0x0200B504 {A@1,$4}
(W) send.slm (1|M0) null r235 r232:1 0x0 0x0200B504 {$5}
(W) send.slm (1|M0) null r236 r233:1 0x0 0x0200B504 {$6}
        sync.allrd null
// The odd chunk of the pair, in the same run or in its own; then the next pair.
(W) add (1|M0) r8.7<1>:d r8.7<0;1,0>:d 1:w {A@1}
(W) and (1|M0) r9.7<1>:d r8.7<0;1,0>:d 1:w {I@1}
(W) cmp (1|M0) (eq)f0.0 null<1>:d r9.7<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LNextPair
(W) cmp (1|M0) (ge)f0.0 null<1>:ud r8.7<0;1,0>:ud r8.3<0;1,0>:ud {A@1}
(W&f0.0) jmpi LNextPair
(W) cmp (1|M0) (ne)f0.0 null<1>:d r8.4<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LChunk
(W) jmpi LRunStart
LNextPair:
(W) add (1|M0) r8.6<1>:d r8.6<0;1,0>:d 8:w {A@1}
(W) jmpi LPair
LScored:
        sync.allwr null
        sync.allrd null
(W) send.ugm (1|M0) r4 r2 null:0 0x0 0x0210001F {A@1,$14}
(W) send.slm (1|M0) r3 r2 null:0 0x0 0x0210001F {$15}
(W) mov (8|M0) null<1>:ud r4.0<1;1,0>:ud {$14.dst}
(W) mov (8|M0) null<1>:ud r3.0<1;1,0>:ud {$15.dst}
(W) mov (1|M0) r3.2<1>:ud 0x0:ud
(W) mov (2|M0) r3.10<1>:ub r2.11<0;1,0>:ub
(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$14}
(W) sync.bar null
        sync.allrd null
// All chunks' decays, peaks and totals: four registers a chunk from r16 on.
(W) mov (8|M0) r152.0<1>:w 0x76543210:v {A@1}
(W) mov (8|M0) r152.0<1>:ud r152.0<1;1,0>:uw {I@1}
(W) shl (8|M0) r152.0<1>:ud r152.0<1;1,0>:ud 8:w {I@1}
(W) mov (1|M0) r153.0<1>:ud r152.1<0;1,0>:ud {I@1}
(W) mov (1|M0) r154.0<1>:ud r152.2<0;1,0>:ud
(W) mov (1|M0) r155.0<1>:ud r152.3<0;1,0>:ud
(W) mov (1|M0) r156.0<1>:ud r152.4<0;1,0>:ud
(W) mov (1|M0) r157.0<1>:ud r152.5<0;1,0>:ud
(W) mov (1|M0) r158.0<1>:ud r152.6<0;1,0>:ud
(W) mov (1|M0) r159.0<1>:ud r152.7<0;1,0>:ud
(W) add (1|M0) r160.0<1>:ud r152.0<0;1,0>:ud 2048:w
(W) add (1|M0) r161.0<1>:ud r153.0<0;1,0>:ud 2048:w {I@7}
(W) add (1|M0) r162.0<1>:ud r154.0<0;1,0>:ud 2048:w
(W) add (1|M0) r163.0<1>:ud r155.0<0;1,0>:ud 2048:w {I@7}
(W) add (1|M0) r164.0<1>:ud r156.0<0;1,0>:ud 2048:w
(W) add (1|M0) r165.0<1>:ud r157.0<0;1,0>:ud 2048:w {I@7}
(W) add (1|M0) r166.0<1>:ud r158.0<0;1,0>:ud 2048:w
(W) add (1|M0) r167.0<1>:ud r159.0<0;1,0>:ud 2048:w {I@7}
(W) add (1|M0) r168.0<1>:ud r160.0<0;1,0>:ud 2048:w
(W) send.slm (1|M0) r16 r152 null:0 0x0 0x0280F500 {A@1,$0}
(W) send.slm (1|M0) r24 r153 null:0 0x0 0x0280F500 {$1}
(W) send.slm (1|M0) r32 r154 null:0 0x0 0x0280F500 {$2}
(W) send.slm (1|M0) r40 r155 null:0 0x0 0x0280F500 {$3}
(W) send.slm (1|M0) r48 r156 null:0 0x0 0x0280F500 {$4}
(W) send.slm (1|M0) r56 r157 null:0 0x0 0x0280F500 {$5}
(W) send.slm (1|M0) r64 r158 null:0 0x0 0x0280F500 {$6}
(W) send.slm (1|M0) r72 r159 null:0 0x0 0x0280F500 {$7}
(W) send.slm (1|M0) r80 r160 null:0 0x0 0x0280F500 {$8}
(W) send.slm (1|M0) r88 r161 null:0 0x0 0x0280F500 {$9}
(W) send.slm (1|M0) r96 r162 null:0 0x0 0x0280F500 {$10}
(W) send.slm (1|M0) r104 r163 null:0 0x0 0x0280F500 {$11}
(W) send.slm (1|M0) r112 r164 null:0 0x0 0x0280F500 {$12}
(W) send.slm (1|M0) r120 r165 null:0 0x0 0x0280F500 {$13}
(W) send.slm (1|M0) r128 r166 null:0 0x0 0x0280F500 {$14}
(W) send.slm (1|M0) r136 r167 null:0 0x0 0x0280F500 {$15}
        sync.allwr ($0)
        sync.allrd ($0)
(W) send.slm (1|M0) r144 r168 null:0 0x0 0x0280F500 {$0}
        sync.allwr null
        sync.allrd null
// r254: the highest peak of each head. r15: the mass, run by run.
(W) mov (8|M0) r254.0<1>:ud 0xFF800000:ud {A@1}
(W) mov (1|M0) a0.4<1>:uw 544:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LBest:
(W) sel (8|M0) (ge)f0.0 r254.0<1>:f r254.0<1;1,0>:f r[a0.4]<1;1,0>:f {A@1}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 128:uw {A@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LBest
(W) mov (8|M0) r11.0<1>:ud 0x0:ud {A@1}
(W) mov (1|M0) a0.4<1>:uw 544:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LMass:
(W) add (8|M0) r12.0<1>:f r[a0.4]<1;1,0>:f -r254.0<1;1,0>:f {A@1}
(W) mov (8|M0) r16.0<1>:ud r[a0.4,32]<1;1,0>:ud {A@1}
(W) mul (8|M0) r12.0<1>:f r12.0<1;1,0>:f 0x3FB8AA3B:f {A@1}
        sync.nop null {A@1}
(W) math.exp (8|M0) r12.0<1>:f r12.0<1;1,0>:f {$1}
(W) mad (8|M0) r11.0<1>:f r11.0<1;0>:f r12.0<1;0>:f r16.0<1>:f {$1.dst}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 128:uw {A@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LMass
// Pass 2. r168-r183: the run's sums, two registers a head; r238-r253: the merged ones.
// r3, r4: rotations that bring code k of a word to bits 9-11, and its sign to bit 15. r14: 0..15.
(W) mov (16|M0) r168.0<1>:ud 0x0:ud {A@1}
(W) mov (16|M0) r170.0<1>:ud 0x0:ud
(W) mov (16|M0) r172.0<1>:ud 0x0:ud
(W) mov (16|M0) r174.0<1>:ud 0x0:ud
(W) mov (16|M0) r176.0<1>:ud 0x0:ud
(W) mov (16|M0) r178.0<1>:ud 0x0:ud
(W) mov (16|M0) r180.0<1>:ud 0x0:ud
(W) mov (16|M0) r182.0<1>:ud 0x0:ud
(W) mov (16|M0) r238.0<1>:ud 0x0:ud
(W) mov (16|M0) r240.0<1>:ud 0x0:ud
(W) mov (16|M0) r242.0<1>:ud 0x0:ud
(W) mov (16|M0) r244.0<1>:ud 0x0:ud
(W) mov (16|M0) r246.0<1>:ud 0x0:ud
(W) mov (16|M0) r248.0<1>:ud 0x0:ud
(W) mov (16|M0) r250.0<1>:ud 0x0:ud
(W) mov (16|M0) r252.0<1>:ud 0x0:ud
(W) mov (8|M0) r3.0<1>:uw 0xD159D159:uv
(W) mov (8|M0) r3.8<1>:uw 0xD159D159:uv
(W) mov (8|M0) r4.0<1>:uw 0x048C048C:uv
(W) mov (8|M0) r4.8<1>:uw 0x048C048C:uv
(W) mov (8|M0) r14.0<1>:uw 0x76543210:uv
(W) add (8|M0) r14.8<1>:uw r14.0<1;1,0>:uw 8:uw {I@1}
(W) mov (1|M0) r9.0<1>:d 0:w
// Ask for chunk r9.0: its positions, then eight code bytes and one scale byte of each row. A lane past the last key takes the first row.
(W) shl (1|M0) r9.6<1>:d r9.0<0;1,0>:d 6:w {I@1}
(W) add (1|M0) r9.1<1>:d r8.5<0;1,0>:d -r9.6<0;1,0>:d {I@1}
(W) sel (1|M0) (lt)f0.0 r9.1<1>:d r9.1<0;1,0>:d 64:w {I@1}
(W) shl (1|M0) r9.6<1>:d r9.0<0;1,0>:d 8:w
(W) add (1|M0) r12.0<1>:d r10.3<0;1,0>:d r9.6<0;1,0>:d {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud
(W) cmp (1|M0) (eq)f0.0 null<1>:d r9.0<0;1,0>:d 32:w {A@1}
(W&f0.0) jmpi LTail0
(W) send.ugm (1|M0) r216 r12 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) jmpi LList0
LTail0:
(W) send.ugm (1|M0) r216 r12 null:0 a0.0 0x2210A500 {ExBSO,A@1,$0}
LList0:
        sync.allwr ($0)
        sync.allrd ($0)
(W) mov (1|M0) r13.7<1>:d r216.0<0;1,0>:d {A@1}
(W) mov (1|M0) r13.0<1>:w r9.2<0;1,0>:w
(W) add (1|M0) r13.1<1>:w r13.0<0;1,0>:w -16:w {I@1}
(W) add (1|M0) r13.2<1>:w r13.0<0;1,0>:w -32:w
(W) add (1|M0) r13.3<1>:w r13.0<0;1,0>:w -48:w
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.0<0;1,0>:w
(W&f0.0) mov (16|M0) r216.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.1<0;1,0>:w
(W&f0.0) mov (16|M0) r218.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.2<0;1,0>:w
(W&f0.0) mov (16|M0) r220.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.3<0;1,0>:w
(W&f0.0) mov (16|M0) r222.0<1>:d r13.7<0;1,0>:d {I@1}
(W) mul (16|M0) r216.0<1>:d r216.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r218.0<1>:d r218.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r220.0<1>:d r220.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r222.0<1>:d r222.0<1;1,0>:d r10.8<0;1,0>:uw {I@4}
(W) add (16|M0) r216.0<1>:d r216.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r218.0<1>:d r218.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r220.0<1>:d r220.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r222.0<1>:d r222.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r224.0<1>:d r216.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r226.0<1>:d r218.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r228.0<1>:d r220.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r230.0<1>:d r222.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) mov (1|M0) a0.0<1>:ud r6.5<0;1,0>:ud
(W) send.ugm (16|M0) r144 r216 null:0 a0.0 0x24400700 {ExBSO,A@1,$0}
(W) send.ugm (16|M0) r148 r218 null:0 a0.0 0x24400700 {ExBSO,$1}
(W) send.ugm (16|M0) r152 r220 null:0 a0.0 0x24400700 {ExBSO,$2}
(W) send.ugm (16|M0) r156 r222 null:0 a0.0 0x24400700 {ExBSO,$3}
(W) send.ugm (16|M0) r160 r224 null:0 a0.0 0x24200900 {ExBSO,$4}
(W) send.ugm (16|M0) r162 r226 null:0 a0.0 0x24200900 {ExBSO,$5}
(W) send.ugm (16|M0) r164 r228 null:0 a0.0 0x24200900 {ExBSO,$6}
(W) send.ugm (16|M0) r166 r230 null:0 a0.0 0x24200900 {ExBSO,$7}
LValues:
        sync.allwr null
        sync.allrd null
(W) mov (1|M0) r8.7<1>:d r9.0<0;1,0>:d {A@1}
(W) mov (1|M0) r9.2<1>:d r9.1<0;1,0>:d
// r192: the chunk's decays, 0 where a run starts; r193: its factors, 0 while its run goes on. Bank 0: none of
// the sums they multiply shares it (in r236 they shared the bank of r172 and r173).
(W) shl (1|M0) r12.0<1>:d r8.7<0;1,0>:d 7:w {I@2}
(W) send.slm (1|M0) r192 r12 null:0 0x0 0x0220D500 {A@1,$0}
(W) add (8|M0) r193.0<1>:f r193.0<1;1,0>:f -r254.0<1;1,0>:f {$0.dst}
(W) mul (8|M0) r193.0<1>:f r193.0<1;1,0>:f 0x3FB8AA3B:f {A@1}
        sync.nop null {A@1}
(W) math.exp (8|M0) r193.0<1>:f r193.0<1;1,0>:f {$1}
// Its weights: heads 0-7 in r16-r79, 64 keys each.
(W) shl (1|M0) r9.6<1>:d r8.7<0;1,0>:d 11:w {A@1}
(W) add (1|M0) r184.0<1>:d r10.2<0;1,0>:d r9.6<0;1,0>:d {I@1}
(W) add (1|M0) r185.0<1>:d r184.0<0;1,0>:d 256:w {I@1}
(W) add (1|M0) r186.0<1>:d r184.0<0;1,0>:d 512:w
(W) add (1|M0) r187.0<1>:d r184.0<0;1,0>:d 768:w
(W) add (1|M0) r188.0<1>:d r184.0<0;1,0>:d 1024:w
(W) add (1|M0) r189.0<1>:d r184.0<0;1,0>:d 1280:w
(W) add (1|M0) r190.0<1>:d r184.0<0;1,0>:d 1536:w
(W) add (1|M0) r191.0<1>:d r184.0<0;1,0>:d 1792:w
(W) mov (1|M0) a0.0<1>:ud r6.7<0;1,0>:ud
(W) send.ugm (1|M0) r16 r184 null:0 a0.0 0x2280F500 {ExBSO,A@1,$8}
(W) send.ugm (1|M0) r24 r185 null:0 a0.0 0x2280F500 {ExBSO,$9}
(W) send.ugm (1|M0) r32 r186 null:0 a0.0 0x2280F500 {ExBSO,$10}
(W) send.ugm (1|M0) r40 r187 null:0 a0.0 0x2280F500 {ExBSO,$11}
(W) send.ugm (1|M0) r48 r188 null:0 a0.0 0x2280F500 {ExBSO,$12}
(W) send.ugm (1|M0) r56 r189 null:0 a0.0 0x2280F500 {ExBSO,$13}
(W) send.ugm (1|M0) r64 r190 null:0 a0.0 0x2280F500 {ExBSO,$14}
(W) send.ugm (1|M0) r72 r191 null:0 a0.0 0x2280F500 {ExBSO,$15}
// Scales, r232-r235 (the load leaves only the low byte of a lane defined): the byte is an FP16 value 2^8 too small; 127 is NaN.
(W) mov (16|M0) r232.0<1>:uw r160.0<4;1,0>:ub
(W) mov (16|M0) r233.0<1>:uw r162.0<4;1,0>:ub
(W) mov (16|M0) r234.0<1>:uw r164.0<4;1,0>:ub
(W) mov (16|M0) r235.0<1>:uw r166.0<4;1,0>:ub
(W) shl (16|M0) r232.0<1>:uw r232.0<1;1,0>:uw 7:w {I@4}
(W) shl (16|M0) r233.0<1>:uw r233.0<1;1,0>:uw 7:w {I@4}
(W) shl (16|M0) r234.0<1>:uw r234.0<1;1,0>:uw 7:w {I@4}
(W) shl (16|M0) r235.0<1>:uw r235.0<1;1,0>:uw 7:w {I@4}
(W) cmp (16|M0) (eq)f0.0 null<1>:uw r232.0<1;1,0>:uw 0x3F80:uw {I@4}
(W) cmp (16|M0) (eq)f0.1 null<1>:uw r233.0<1;1,0>:uw 0x3F80:uw {I@4}
(W) cmp (16|M0) (eq)f1.0 null<1>:uw r234.0<1;1,0>:uw 0x3F80:uw {I@4}
(W) cmp (16|M0) (eq)f1.1 null<1>:uw r235.0<1;1,0>:uw 0x3F80:uw {I@4}
// Scales 2^14 too large, as in the key pass; the values come out 2^8 too small and the weights below are 2^8 too large.
(W) mul (16|M0) r232.0<1>:hf r232.0<1;1,0>:hf 0x7400:hf {I@4}
(W) mul (16|M0) r233.0<1>:hf r233.0<1;1,0>:hf 0x7400:hf {I@3}
(W) mul (16|M0) r234.0<1>:hf r234.0<1;1,0>:hf 0x7400:hf {I@2}
(W) mul (16|M0) r235.0<1>:hf r235.0<1;1,0>:hf 0x7400:hf {I@1}
(W&f0.0) mov (16|M0) r232.0<1>:uw 0x7FFF:uw {F@4}
(W&f0.1) mov (16|M0) r233.0<1>:uw 0x7FFF:uw {F@3}
(W&f1.0) mov (16|M0) r234.0<1>:uw 0x7FFF:uw {F@2}
(W&f1.1) mov (16|M0) r235.0<1>:uw 0x7FFF:uw {F@1}
// Codes, eight rows a turn: r80-r143 take the sixteen FP16 values of each row.
(W) add (1|M0) r9.6<1>:d r9.2<0;1,0>:d 7:w
(W) shr (1|M0) r9.3<1>:ud r9.6<0;1,0>:ud 3:w {I@1}
(W) mov (1|M0) r9.5<1>:d r9.3<0;1,0>:d {I@1}
(W) mov (1|M0) a0.4<1>:uw 4608:uw
(W) mov (1|M0) a0.5<1>:uw 2560:uw
(W) mov (1|M0) a0.6<1>:uw 7424:uw {A@1}
LUnpack:
(W) rol (16|M0) r216.0<1>:uw r[a0.4,0]<1;4,0>:uw r3.0<1;1,0>:uw {A@1}
(W) rol (16|M0) r217.0<1>:uw r[a0.4,8]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r218.0<1>:uw r[a0.4,16]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r219.0<1>:uw r[a0.4,24]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r220.0<1>:uw r[a0.4,32]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r221.0<1>:uw r[a0.4,40]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r222.0<1>:uw r[a0.4,48]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r223.0<1>:uw r[a0.4,56]<1;4,0>:uw r3.0<1;1,0>:uw
(W) rol (16|M0) r224.0<1>:uw r[a0.4,0]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r225.0<1>:uw r[a0.4,8]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r226.0<1>:uw r[a0.4,16]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r227.0<1>:uw r[a0.4,24]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r228.0<1>:uw r[a0.4,32]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r229.0<1>:uw r[a0.4,40]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r230.0<1>:uw r[a0.4,48]<1;4,0>:uw r4.0<1;1,0>:uw
(W) rol (16|M0) r231.0<1>:uw r[a0.4,56]<1;4,0>:uw r4.0<1;1,0>:uw
(W) bfn.0xCA (16|M0) r216.0<1>:uw r216.0<1;0>:uw r224.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r217.0<1>:uw r217.0<1;0>:uw r225.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r218.0<1>:uw r218.0<1;0>:uw r226.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r219.0<1>:uw r219.0<1;0>:uw r227.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r220.0<1>:uw r220.0<1;0>:uw r228.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r221.0<1>:uw r221.0<1;0>:uw r229.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r222.0<1>:uw r222.0<1;0>:uw r230.0<1;0>:uw 0x8000:uw {I@7}
(W) bfn.0xCA (16|M0) r223.0<1>:uw r223.0<1;0>:uw r231.0<1;0>:uw 0x8000:uw {I@7}
(W) and (16|M0) r216.0<1>:uw r216.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r217.0<1>:uw r217.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r218.0<1>:uw r218.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r219.0<1>:uw r219.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r220.0<1>:uw r220.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r221.0<1>:uw r221.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r222.0<1>:uw r222.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) and (16|M0) r223.0<1>:uw r223.0<1;1,0>:uw 0x8E00:uw {I@7}
(W) mul (16|M0) r[a0.5,0]<1>:hf r216.0<1;1,0>:hf r[a0.6,0]<0;1,0>:hf {A@1}
(W) mul (16|M0) r[a0.5,32]<1>:hf r217.0<1;1,0>:hf r[a0.6,2]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,64]<1>:hf r218.0<1;1,0>:hf r[a0.6,4]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,96]<1>:hf r219.0<1;1,0>:hf r[a0.6,6]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,128]<1>:hf r220.0<1;1,0>:hf r[a0.6,8]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,160]<1>:hf r221.0<1;1,0>:hf r[a0.6,10]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,192]<1>:hf r222.0<1;1,0>:hf r[a0.6,12]<0;1,0>:hf {F@7}
(W) mul (16|M0) r[a0.5,224]<1>:hf r223.0<1;1,0>:hf r[a0.6,14]<0;1,0>:hf {F@7}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 64:uw
(W) add (1|M0) a0.5<1>:uw a0.5<0;1,0>:uw 256:uw {A@1}
(W) add (1|M0) a0.6<1>:uw a0.6<0;1,0>:uw 16:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d -1:w
(W) cmp (1|M0) (gt)f0.0 null<1>:d r9.5<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LUnpack
        sync.allwr ($1)
// The next chunk's rows are on their way while this one is summed.
(W) add (1|M0) r9.0<1>:d r8.7<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (ge)f0.0 null<1>:d r9.0<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LNoFetch
// Ask for chunk r9.0: its positions, then eight code bytes and one scale byte of each row. A lane past the last key takes the first row.
(W) shl (1|M0) r9.6<1>:d r9.0<0;1,0>:d 6:w {A@1}
(W) add (1|M0) r9.1<1>:d r8.5<0;1,0>:d -r9.6<0;1,0>:d {I@1}
(W) sel (1|M0) (lt)f0.0 r9.1<1>:d r9.1<0;1,0>:d 64:w {I@1}
(W) shl (1|M0) r9.6<1>:d r9.0<0;1,0>:d 8:w
(W) add (1|M0) r12.0<1>:d r10.3<0;1,0>:d r9.6<0;1,0>:d {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud
(W) cmp (1|M0) (eq)f0.0 null<1>:d r9.0<0;1,0>:d 32:w {A@1}
(W&f0.0) jmpi LTail1
(W) send.ugm (1|M0) r216 r12 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) jmpi LList1
LTail1:
(W) send.ugm (1|M0) r216 r12 null:0 a0.0 0x2210A500 {ExBSO,A@1,$0}
LList1:
        sync.allwr ($0)
        sync.allrd ($0)
(W) mov (1|M0) r13.7<1>:d r216.0<0;1,0>:d {A@1}
(W) mov (1|M0) r13.0<1>:w r9.2<0;1,0>:w
(W) add (1|M0) r13.1<1>:w r13.0<0;1,0>:w -16:w {I@1}
(W) add (1|M0) r13.2<1>:w r13.0<0;1,0>:w -32:w
(W) add (1|M0) r13.3<1>:w r13.0<0;1,0>:w -48:w
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.0<0;1,0>:w
(W&f0.0) mov (16|M0) r216.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.1<0;1,0>:w
(W&f0.0) mov (16|M0) r218.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.2<0;1,0>:w
(W&f0.0) mov (16|M0) r220.0<1>:d r13.7<0;1,0>:d {I@1}
(W) cmp (16|M0) (ge)f0.0 null<1>:w r14.0<1;1,0>:w r13.3<0;1,0>:w
(W&f0.0) mov (16|M0) r222.0<1>:d r13.7<0;1,0>:d {I@1}
(W) mul (16|M0) r216.0<1>:d r216.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r218.0<1>:d r218.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r220.0<1>:d r220.0<1;1,0>:d r10.8<0;1,0>:uw
(W) mul (16|M0) r222.0<1>:d r222.0<1;1,0>:d r10.8<0;1,0>:uw {I@4}
(W) add (16|M0) r216.0<1>:d r216.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r218.0<1>:d r218.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r220.0<1>:d r220.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r222.0<1>:d r222.0<1;1,0>:d r10.6<0;1,0>:d {I@4}
(W) add (16|M0) r224.0<1>:d r216.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r226.0<1>:d r218.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r228.0<1>:d r220.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) add (16|M0) r230.0<1>:d r222.0<1;1,0>:d r10.7<0;1,0>:d {I@4}
(W) mov (1|M0) a0.0<1>:ud r6.5<0;1,0>:ud
(W) send.ugm (16|M0) r144 r216 null:0 a0.0 0x24400700 {ExBSO,A@1,$0}
(W) send.ugm (16|M0) r148 r218 null:0 a0.0 0x24400700 {ExBSO,$1}
(W) send.ugm (16|M0) r152 r220 null:0 a0.0 0x24400700 {ExBSO,$2}
(W) send.ugm (16|M0) r156 r222 null:0 a0.0 0x24400700 {ExBSO,$3}
(W) send.ugm (16|M0) r160 r224 null:0 a0.0 0x24200900 {ExBSO,$4}
(W) send.ugm (16|M0) r162 r226 null:0 a0.0 0x24200900 {ExBSO,$5}
(W) send.ugm (16|M0) r164 r228 null:0 a0.0 0x24200900 {ExBSO,$6}
(W) send.ugm (16|M0) r166 r230 null:0 a0.0 0x24200900 {ExBSO,$7}
LNoFetch:
        sync.allwr ($8,$9,$10,$11,$12,$13,$14,$15)
// The weights times 2^8, as the values are 2^8 too small: the same products, exactly.
(W) mul (16|M0) r16.0<1>:f r16.0<1;1,0>:f 256.0:f {A@1}
(W) mul (16|M0) r18.0<1>:f r18.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r20.0<1>:f r20.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r22.0<1>:f r22.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r24.0<1>:f r24.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r26.0<1>:f r26.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r28.0<1>:f r28.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r30.0<1>:f r30.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r32.0<1>:f r32.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r34.0<1>:f r34.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r36.0<1>:f r36.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r38.0<1>:f r38.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r40.0<1>:f r40.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r42.0<1>:f r42.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r44.0<1>:f r44.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r46.0<1>:f r46.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r48.0<1>:f r48.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r50.0<1>:f r50.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r52.0<1>:f r52.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r54.0<1>:f r54.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r56.0<1>:f r56.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r58.0<1>:f r58.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r60.0<1>:f r60.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r62.0<1>:f r62.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r64.0<1>:f r64.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r66.0<1>:f r66.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r68.0<1>:f r68.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r70.0<1>:f r70.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r72.0<1>:f r72.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r74.0<1>:f r74.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r76.0<1>:f r76.0<1;1,0>:f 256.0:f
(W) mul (16|M0) r78.0<1>:f r78.0<1;1,0>:f 256.0:f
(W) mul (8|M0) acc0.0<1>:f r168.0<1;1,0>:f r192.0<0;1,0>:f {A@1}
(W) mul (8|M0) acc1.0<1>:f r169.0<1;1,0>:f r192.0<0;1,0>:f
(W) mul (8|M0) acc2.0<1>:f r170.0<1;1,0>:f r192.1<0;1,0>:f
(W) mul (8|M0) acc3.0<1>:f r171.0<1;1,0>:f r192.1<0;1,0>:f
(W) mul (8|M0) acc4.0<1>:f r172.0<1;1,0>:f r192.2<0;1,0>:f
(W) mul (8|M0) acc5.0<1>:f r173.0<1;1,0>:f r192.2<0;1,0>:f
(W) mul (8|M0) acc6.0<1>:f r174.0<1;1,0>:f r192.3<0;1,0>:f
(W) mul (8|M0) acc7.0<1>:f r175.0<1;1,0>:f r192.3<0;1,0>:f
(W) mov (1|M0) a0.4<1>:uw 512:uw
(W) mov (1|M0) a0.5<1>:uw 768:uw
(W) mov (1|M0) a0.6<1>:uw 1024:uw
(W) mov (1|M0) a0.7<1>:uw 1280:uw
(W) mov (1|M0) a0.8<1>:uw 2560:uw
(W) mov (1|M0) r9.5<1>:d r9.3<0;1,0>:d
LSum0:
(W) mov (8|M0) r212.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
(W) mov (8|M0) r213.0<1>:ud r[a0.5]<1;1,0>:ud
(W) mov (8|M0) r214.0<1>:ud r[a0.6]<1;1,0>:ud
(W) mov (8|M0) r215.0<1>:ud r[a0.7]<1;1,0>:ud
(W) mov (16|M0) r196.0<1>:f r[a0.8,0]<1;1,0>:hf
(W) mov (16|M0) r198.0<1>:f r[a0.8,32]<1;1,0>:hf
(W) mov (16|M0) r200.0<1>:f r[a0.8,64]<1;1,0>:hf
(W) mov (16|M0) r202.0<1>:f r[a0.8,96]<1;1,0>:hf
(W) mov (16|M0) r204.0<1>:f r[a0.8,128]<1;1,0>:hf
(W) mov (16|M0) r206.0<1>:f r[a0.8,160]<1;1,0>:hf
(W) mov (16|M0) r208.0<1>:f r[a0.8,192]<1;1,0>:hf
(W) mov (16|M0) r210.0<1>:f r[a0.8,224]<1;1,0>:hf
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r212.0<0>:f {A@4}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r197.0<1;0>:f r212.0<0>:f
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r213.0<0>:f {I@3}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r213.0<0>:f
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r214.0<0>:f {I@2}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r214.0<0>:f
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r196.0<1;0>:f r215.0<0>:f {I@1}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r197.0<1;0>:f r215.0<0>:f
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r198.0<1;0>:f r212.1<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r199.0<1;0>:f r212.1<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r213.1<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r199.0<1;0>:f r213.1<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r214.1<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r214.1<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r215.1<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r215.1<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r212.2<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r212.2<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r200.0<1;0>:f r213.2<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r201.0<1;0>:f r213.2<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r200.0<1;0>:f r214.2<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r201.0<1;0>:f r214.2<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r215.2<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r215.2<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r212.3<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r212.3<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r213.3<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r213.3<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r202.0<1;0>:f r214.3<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r203.0<1;0>:f r214.3<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r202.0<1;0>:f r215.3<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r203.0<1;0>:f r215.3<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r212.4<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r205.0<1;0>:f r212.4<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r213.4<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r213.4<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r214.4<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r214.4<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r204.0<1;0>:f r215.4<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r205.0<1;0>:f r215.4<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r206.0<1;0>:f r212.5<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r207.0<1;0>:f r212.5<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r213.5<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r207.0<1;0>:f r213.5<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r214.5<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r214.5<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r215.5<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r215.5<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r212.6<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r209.0<1;0>:f r212.6<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r208.0<1;0>:f r213.6<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r209.0<1;0>:f r213.6<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r208.0<1;0>:f r214.6<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r209.0<1;0>:f r214.6<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r215.6<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r215.6<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r210.0<1;0>:f r212.7<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r211.0<1;0>:f r212.7<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r213.7<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r211.0<1;0>:f r213.7<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r210.0<1;0>:f r214.7<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r211.0<1;0>:f r214.7<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r210.0<1;0>:f r215.7<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r211.0<1;0>:f r215.7<0>:f {F@7}
(W) add (4|M0) a0.4<1>:uw a0.4<1;1,0>:uw 32:uw
(W) add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 256:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d -1:w
(W) cmp (1|M0) (gt)f0.0 null<1>:d r9.5<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LSum0
(W) mov (8|M0) r168.0<1>:f acc0.0<1;1,0>:f {A@1}
(W) mov (8|M0) r169.0<1>:f acc1.0<1;1,0>:f
(W) mov (8|M0) r170.0<1>:f acc2.0<1;1,0>:f
(W) mov (8|M0) r171.0<1>:f acc3.0<1;1,0>:f
(W) mov (8|M0) r172.0<1>:f acc4.0<1;1,0>:f
(W) mov (8|M0) r173.0<1>:f acc5.0<1;1,0>:f
(W) mov (8|M0) r174.0<1>:f acc6.0<1;1,0>:f
(W) mov (8|M0) r175.0<1>:f acc7.0<1;1,0>:f
(W) mad (8|M0) r238.0<1>:f r238.0<1;0>:f acc0.0<1;0>:f r193.0<0>:f
(W) mad (8|M0) r239.0<1>:f r239.0<1;0>:f acc1.0<1;0>:f r193.0<0>:f
(W) mad (8|M0) r240.0<1>:f r240.0<1;0>:f acc2.0<1;0>:f r193.1<0>:f
(W) mad (8|M0) r241.0<1>:f r241.0<1;0>:f acc3.0<1;0>:f r193.1<0>:f
(W) mad (8|M0) r242.0<1>:f r242.0<1;0>:f acc4.0<1;0>:f r193.2<0>:f
(W) mad (8|M0) r243.0<1>:f r243.0<1;0>:f acc5.0<1;0>:f r193.2<0>:f
(W) mad (8|M0) r244.0<1>:f r244.0<1;0>:f acc6.0<1;0>:f r193.3<0>:f
(W) mad (8|M0) r245.0<1>:f r245.0<1;0>:f acc7.0<1;0>:f r193.3<0>:f
(W) mul (8|M0) acc0.0<1>:f r176.0<1;1,0>:f r192.4<0;1,0>:f {A@1}
(W) mul (8|M0) acc1.0<1>:f r177.0<1;1,0>:f r192.4<0;1,0>:f
(W) mul (8|M0) acc2.0<1>:f r178.0<1;1,0>:f r192.5<0;1,0>:f
(W) mul (8|M0) acc3.0<1>:f r179.0<1;1,0>:f r192.5<0;1,0>:f
(W) mul (8|M0) acc4.0<1>:f r180.0<1;1,0>:f r192.6<0;1,0>:f
(W) mul (8|M0) acc5.0<1>:f r181.0<1;1,0>:f r192.6<0;1,0>:f
(W) mul (8|M0) acc6.0<1>:f r182.0<1;1,0>:f r192.7<0;1,0>:f
(W) mul (8|M0) acc7.0<1>:f r183.0<1;1,0>:f r192.7<0;1,0>:f
(W) mov (1|M0) a0.4<1>:uw 1536:uw
(W) mov (1|M0) a0.5<1>:uw 1792:uw
(W) mov (1|M0) a0.6<1>:uw 2048:uw
(W) mov (1|M0) a0.7<1>:uw 2304:uw
(W) mov (1|M0) a0.8<1>:uw 2560:uw
(W) mov (1|M0) r9.5<1>:d r9.3<0;1,0>:d
LSum1:
(W) mov (8|M0) r212.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
(W) mov (8|M0) r213.0<1>:ud r[a0.5]<1;1,0>:ud
(W) mov (8|M0) r214.0<1>:ud r[a0.6]<1;1,0>:ud
(W) mov (8|M0) r215.0<1>:ud r[a0.7]<1;1,0>:ud
(W) mov (16|M0) r196.0<1>:f r[a0.8,0]<1;1,0>:hf
(W) mov (16|M0) r198.0<1>:f r[a0.8,32]<1;1,0>:hf
(W) mov (16|M0) r200.0<1>:f r[a0.8,64]<1;1,0>:hf
(W) mov (16|M0) r202.0<1>:f r[a0.8,96]<1;1,0>:hf
(W) mov (16|M0) r204.0<1>:f r[a0.8,128]<1;1,0>:hf
(W) mov (16|M0) r206.0<1>:f r[a0.8,160]<1;1,0>:hf
(W) mov (16|M0) r208.0<1>:f r[a0.8,192]<1;1,0>:hf
(W) mov (16|M0) r210.0<1>:f r[a0.8,224]<1;1,0>:hf
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r212.0<0>:f {A@4}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r197.0<1;0>:f r212.0<0>:f
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r213.0<0>:f {I@3}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r213.0<0>:f
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r214.0<0>:f {I@2}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r214.0<0>:f
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r196.0<1;0>:f r215.0<0>:f {I@1}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r197.0<1;0>:f r215.0<0>:f
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r198.0<1;0>:f r212.1<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r199.0<1;0>:f r212.1<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r198.0<1;0>:f r213.1<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r199.0<1;0>:f r213.1<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r198.0<1;0>:f r214.1<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r199.0<1;0>:f r214.1<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r198.0<1;0>:f r215.1<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r199.0<1;0>:f r215.1<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r200.0<1;0>:f r212.2<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r201.0<1;0>:f r212.2<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r200.0<1;0>:f r213.2<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r201.0<1;0>:f r213.2<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r200.0<1;0>:f r214.2<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r201.0<1;0>:f r214.2<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r200.0<1;0>:f r215.2<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r201.0<1;0>:f r215.2<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r202.0<1;0>:f r212.3<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r203.0<1;0>:f r212.3<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r202.0<1;0>:f r213.3<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r203.0<1;0>:f r213.3<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r202.0<1;0>:f r214.3<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r203.0<1;0>:f r214.3<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r202.0<1;0>:f r215.3<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r203.0<1;0>:f r215.3<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r204.0<1;0>:f r212.4<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r205.0<1;0>:f r212.4<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r204.0<1;0>:f r213.4<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r205.0<1;0>:f r213.4<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r204.0<1;0>:f r214.4<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r205.0<1;0>:f r214.4<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r204.0<1;0>:f r215.4<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r205.0<1;0>:f r215.4<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r206.0<1;0>:f r212.5<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r207.0<1;0>:f r212.5<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r206.0<1;0>:f r213.5<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r207.0<1;0>:f r213.5<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r206.0<1;0>:f r214.5<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r207.0<1;0>:f r214.5<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r206.0<1;0>:f r215.5<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r207.0<1;0>:f r215.5<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r208.0<1;0>:f r212.6<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r209.0<1;0>:f r212.6<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r208.0<1;0>:f r213.6<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r209.0<1;0>:f r213.6<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r208.0<1;0>:f r214.6<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r209.0<1;0>:f r214.6<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r208.0<1;0>:f r215.6<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r209.0<1;0>:f r215.6<0>:f {F@7}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r210.0<1;0>:f r212.7<0>:f {F@7}
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r211.0<1;0>:f r212.7<0>:f {F@7}
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r210.0<1;0>:f r213.7<0>:f {F@7}
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r211.0<1;0>:f r213.7<0>:f {F@7}
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r210.0<1;0>:f r214.7<0>:f {F@7}
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r211.0<1;0>:f r214.7<0>:f {F@7}
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r210.0<1;0>:f r215.7<0>:f {F@7}
(W) mad (8|M0) acc7.0<1>:f acc7.0<1;0>:f r211.0<1;0>:f r215.7<0>:f {F@7}
(W) add (4|M0) a0.4<1>:uw a0.4<1;1,0>:uw 32:uw
(W) add (1|M0) a0.8<1>:uw a0.8<0;1,0>:uw 256:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d -1:w
(W) cmp (1|M0) (gt)f0.0 null<1>:d r9.5<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LSum1
(W) mov (8|M0) r176.0<1>:f acc0.0<1;1,0>:f {A@1}
(W) mov (8|M0) r177.0<1>:f acc1.0<1;1,0>:f
(W) mov (8|M0) r178.0<1>:f acc2.0<1;1,0>:f
(W) mov (8|M0) r179.0<1>:f acc3.0<1;1,0>:f
(W) mov (8|M0) r180.0<1>:f acc4.0<1;1,0>:f
(W) mov (8|M0) r181.0<1>:f acc5.0<1;1,0>:f
(W) mov (8|M0) r182.0<1>:f acc6.0<1;1,0>:f
(W) mov (8|M0) r183.0<1>:f acc7.0<1;1,0>:f
(W) mad (8|M0) r246.0<1>:f r246.0<1;0>:f acc0.0<1;0>:f r193.4<0>:f
(W) mad (8|M0) r247.0<1>:f r247.0<1;0>:f acc1.0<1;0>:f r193.4<0>:f
(W) mad (8|M0) r248.0<1>:f r248.0<1;0>:f acc2.0<1;0>:f r193.5<0>:f
(W) mad (8|M0) r249.0<1>:f r249.0<1;0>:f acc3.0<1;0>:f r193.5<0>:f
(W) mad (8|M0) r250.0<1>:f r250.0<1;0>:f acc4.0<1;0>:f r193.6<0>:f
(W) mad (8|M0) r251.0<1>:f r251.0<1;0>:f acc5.0<1;0>:f r193.6<0>:f
(W) mad (8|M0) r252.0<1>:f r252.0<1;0>:f acc6.0<1;0>:f r193.7<0>:f
(W) mad (8|M0) r253.0<1>:f r253.0<1;0>:f acc7.0<1;0>:f r193.7<0>:f
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.0<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LValues
// Gate and Q16. v = sum / mass / (1 + exp(-gate)); a block of 32 channels, held by the two threads of a pair, shares one scale.
        sync.allwr null
        sync.allrd null
        sync.nop null {A@1}
(W) math.inv (8|M0) r11.0<1>:f r11.0<1;1,0>:f {$8}
(W) mov (1|M0) a0.0<1>:ud r6.3<0;1,0>:ud {A@1}
(W) mov (1|M0) r16.0<1>:d r10.1<0;1,0>:d
(W) add (1|M0) r17.0<1>:d r16.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r18.0<1>:d r17.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r19.0<1>:d r18.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r20.0<1>:d r19.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r21.0<1>:d r20.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r22.0<1>:d r21.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r23.0<1>:d r22.0<0;1,0>:d 2048:w {I@1}
(W) send.ugm (1|M0) r32 r16 null:0 a0.0 0x2220D500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r34 r17 null:0 a0.0 0x2220D500 {ExBSO,$1}
(W) send.ugm (1|M0) r36 r18 null:0 a0.0 0x2220D500 {ExBSO,$2}
(W) send.ugm (1|M0) r38 r19 null:0 a0.0 0x2220D500 {ExBSO,$3}
(W) send.ugm (1|M0) r40 r20 null:0 a0.0 0x2220D500 {ExBSO,$4}
(W) send.ugm (1|M0) r42 r21 null:0 a0.0 0x2220D500 {ExBSO,$5}
(W) send.ugm (1|M0) r44 r22 null:0 a0.0 0x2220D500 {ExBSO,$6}
(W) send.ugm (1|M0) r46 r23 null:0 a0.0 0x2220D500 {ExBSO,$7}
        sync.allwr null
        sync.allrd null
(W) mul (16|M0) r48.0<1>:f r238.0<1;1,0>:f r11.0<0;1,0>:f {A@1}
(W) mul (16|M0) r50.0<1>:f r240.0<1;1,0>:f r11.1<0;1,0>:f
(W) mul (16|M0) r52.0<1>:f r242.0<1;1,0>:f r11.2<0;1,0>:f
(W) mul (16|M0) r54.0<1>:f r244.0<1;1,0>:f r11.3<0;1,0>:f
(W) mul (16|M0) r56.0<1>:f r246.0<1;1,0>:f r11.4<0;1,0>:f
(W) mul (16|M0) r58.0<1>:f r248.0<1;1,0>:f r11.5<0;1,0>:f
(W) mul (16|M0) r60.0<1>:f r250.0<1;1,0>:f r11.6<0;1,0>:f
(W) mul (16|M0) r62.0<1>:f r252.0<1;1,0>:f r11.7<0;1,0>:f
(W) mul (16|M0) r32.0<1>:f r32.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r34.0<1>:f r34.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r36.0<1>:f r36.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r38.0<1>:f r38.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r40.0<1>:f r40.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r42.0<1>:f r42.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r44.0<1>:f r44.0<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r46.0<1>:f r46.0<1;1,0>:f 0xBFB8AA3B:f
        sync.nop null {A@1}
(W) math.exp (8|M0) r32.0<1>:f r32.0<1;1,0>:f {$0}
(W) math.exp (8|M0) r33.0<1>:f r33.0<1;1,0>:f {$1}
(W) math.exp (8|M0) r34.0<1>:f r34.0<1;1,0>:f {$2}
(W) math.exp (8|M0) r35.0<1>:f r35.0<1;1,0>:f {$3}
(W) math.exp (8|M0) r36.0<1>:f r36.0<1;1,0>:f {$4}
(W) math.exp (8|M0) r37.0<1>:f r37.0<1;1,0>:f {$5}
(W) math.exp (8|M0) r38.0<1>:f r38.0<1;1,0>:f {$6}
(W) math.exp (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$7}
(W) math.exp (8|M0) r40.0<1>:f r40.0<1;1,0>:f {$8}
(W) math.exp (8|M0) r41.0<1>:f r41.0<1;1,0>:f {$9}
(W) math.exp (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$10}
(W) math.exp (8|M0) r43.0<1>:f r43.0<1;1,0>:f {$11}
(W) math.exp (8|M0) r44.0<1>:f r44.0<1;1,0>:f {$12}
(W) math.exp (8|M0) r45.0<1>:f r45.0<1;1,0>:f {$13}
(W) math.exp (8|M0) r46.0<1>:f r46.0<1;1,0>:f {$14}
(W) math.exp (8|M0) r47.0<1>:f r47.0<1;1,0>:f {$15}
        sync.allwr null
(W) add (16|M0) r32.0<1>:f r32.0<1;1,0>:f 1.0:f
(W) add (16|M0) r34.0<1>:f r34.0<1;1,0>:f 1.0:f
(W) add (16|M0) r36.0<1>:f r36.0<1;1,0>:f 1.0:f
(W) add (16|M0) r38.0<1>:f r38.0<1;1,0>:f 1.0:f
(W) add (16|M0) r40.0<1>:f r40.0<1;1,0>:f 1.0:f
(W) add (16|M0) r42.0<1>:f r42.0<1;1,0>:f 1.0:f
(W) add (16|M0) r44.0<1>:f r44.0<1;1,0>:f 1.0:f
(W) add (16|M0) r46.0<1>:f r46.0<1;1,0>:f 1.0:f
        sync.nop null {A@1}
(W) math.inv (8|M0) r32.0<1>:f r32.0<1;1,0>:f {$0}
(W) math.inv (8|M0) r33.0<1>:f r33.0<1;1,0>:f {$1}
(W) math.inv (8|M0) r34.0<1>:f r34.0<1;1,0>:f {$2}
(W) math.inv (8|M0) r35.0<1>:f r35.0<1;1,0>:f {$3}
(W) math.inv (8|M0) r36.0<1>:f r36.0<1;1,0>:f {$4}
(W) math.inv (8|M0) r37.0<1>:f r37.0<1;1,0>:f {$5}
(W) math.inv (8|M0) r38.0<1>:f r38.0<1;1,0>:f {$6}
(W) math.inv (8|M0) r39.0<1>:f r39.0<1;1,0>:f {$7}
(W) math.inv (8|M0) r40.0<1>:f r40.0<1;1,0>:f {$8}
(W) math.inv (8|M0) r41.0<1>:f r41.0<1;1,0>:f {$9}
(W) math.inv (8|M0) r42.0<1>:f r42.0<1;1,0>:f {$10}
(W) math.inv (8|M0) r43.0<1>:f r43.0<1;1,0>:f {$11}
(W) math.inv (8|M0) r44.0<1>:f r44.0<1;1,0>:f {$12}
(W) math.inv (8|M0) r45.0<1>:f r45.0<1;1,0>:f {$13}
(W) math.inv (8|M0) r46.0<1>:f r46.0<1;1,0>:f {$14}
(W) math.inv (8|M0) r47.0<1>:f r47.0<1;1,0>:f {$15}
        sync.allwr null
(W) mul (16|M0) r48.0<1>:f r48.0<1;1,0>:f r32.0<1;1,0>:f
(W) mul (16|M0) r50.0<1>:f r50.0<1;1,0>:f r34.0<1;1,0>:f
(W) mul (16|M0) r52.0<1>:f r52.0<1;1,0>:f r36.0<1;1,0>:f
(W) mul (16|M0) r54.0<1>:f r54.0<1;1,0>:f r38.0<1;1,0>:f
(W) mul (16|M0) r56.0<1>:f r56.0<1;1,0>:f r40.0<1;1,0>:f
(W) mul (16|M0) r58.0<1>:f r58.0<1;1,0>:f r42.0<1;1,0>:f
(W) mul (16|M0) r60.0<1>:f r60.0<1;1,0>:f r44.0<1;1,0>:f
(W) mul (16|M0) r62.0<1>:f r62.0<1;1,0>:f r46.0<1;1,0>:f
// The largest value of each head, r80, and with the other thread's the block's.
(W) mov (1|M0) a0.4<1>:uw 1536:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 2560:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LMax:
(W) mov (8|M0) r64.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
(W) mov (8|M0) r66.0<1>:ud r[a0.4,32]<1;1,0>:ud
(W) sel (8|M0) (ge)f0.0 r64.0<1>:f (abs)r64.0<1;1,0>:f (abs)r66.0<1;1,0>:f {I@1}
(W) mov (4|M0) r66.0<1>:ud r64.4<1;1,0>:ud {F@1}
(W) sel (4|M0) (ge)f0.0 r64.0<1>:f r64.0<1;1,0>:f r66.0<1;1,0>:f {I@1}
(W) mov (2|M0) r66.0<1>:ud r64.2<1;1,0>:ud {F@1}
(W) sel (2|M0) (ge)f0.0 r64.0<1>:f r64.0<1;1,0>:f r66.0<1;1,0>:f {I@1}
(W) sel (1|M0) (ge)f0.0 r64.0<1>:f r64.0<0;1,0>:f r64.1<0;1,0>:f {F@1}
(W) mov (1|M0) r[a0.5]<1>:ud r64.0<0;1,0>:ud {A@1}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 64:uw
(W) add (1|M0) a0.5<1>:uw a0.5<0;1,0>:uw 4:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 8:w {A@1}
(W&f0.0) jmpi LMax
(W) shl (1|M0) r12.0<1>:d r8.0<0;1,0>:d 5:w {A@1}
(W) add (1|M0) r12.0<1>:d r12.0<0;1,0>:d 8192:w {I@1}
(W) xor (1|M0) r13.0<1>:d r12.0<0;1,0>:d 32:w {I@1}
(W) send.slm (1|M0) null r12 r80:1 0x0 0x0200C504 {A@1,$0}
(W) send.slm (1|M0) r3 r2 null:0 0x0 0x0210001F {A@1,$15}
(W) mov (8|M0) null<1>:ud r3.0<1;1,0>:ud {$15.dst}
(W) mov (1|M0) r3.2<1>:ud 0x0:ud
(W) mov (2|M0) r3.10<1>:ub r2.11<0;1,0>:ub
(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$14}
(W) sync.bar null
        sync.allrd null
(W) send.slm (1|M0) r82 r13 null:0 0x0 0x0210C500 {A@1,$1}
(W) sel (8|M0) (ge)f0.0 r80.0<1>:f r80.0<1;1,0>:f r82.0<1;1,0>:f {$1.dst}
        sync.nop null {A@1}
(W) math.inv (8|M0) r14.0<1>:f r80.0<1;1,0>:f {$2}
        sync.allwr ($2)
(W) mul (8|M0) r14.0<1>:f r14.0<1;1,0>:f 32767.0:f {A@1}
(W) cmp (8|M0) (gt)f0.0 null<1>:f r80.0<1;1,0>:f 0x0:f
(W&~f0.0) mov (8|M0) r14.0<1>:ud 0x0:ud {F@1}
(W) mul (8|M0) r80.0<1>:f r80.0<1;1,0>:f 0x38000100:f
// Block = (key head 8 + head) 8 + thread / 2. Both threads store the same scale at word block m + token.
(W) mov (8|M0) r83.0<1>:w 0x76543210:v
(W) mov (8|M0) r83.0<1>:d r83.0<1;1,0>:uw {I@1}
(W) shl (1|M0) r9.6<1>:d r2.1<0;1,0>:d 3:w
(W) add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r9.6<0;1,0>:d {I@1}
(W) shl (8|M0) r83.0<1>:d r83.0<1;1,0>:d 3:w {I@1}
(W) shr (1|M0) r9.6<1>:ud r8.0<0;1,0>:ud 1:w
(W) add (8|M0) r83.0<1>:d r83.0<1;1,0>:d r9.6<0;1,0>:d {I@1}
(W) add (1|M0) r9.7<1>:d r6.1<0;1,0>:d r8.2<0;1,0>:d
(W) mul (8|M0) r84.0<1>:d r83.0<1;1,0>:d r6.0<0;1,0>:uw {I@2}
(W) add (8|M0) r84.0<1>:d r84.0<1;1,0>:d r9.7<0;1,0>:d {I@1}
(W) shl (8|M0) r84.0<1>:d r84.0<1;1,0>:d 2:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r7.0<0;1,0>:ud
(W) send.ugm (8|M0) null r84 r80:1 a0.0 0x22000504 {ExBSO,A@1,$3}
// Tile word m blocks + ((token / 8) blocks + block) 128 + (token % 8) 8 + 4 (thread & 1), blocks = 64 a key head; low bytes 64 on.
(W) shl (1|M0) r9.0<1>:d r5.7<0;1,0>:d 6:w
(W) shr (1|M0) r9.1<1>:ud r9.7<0;1,0>:ud 3:w
(W) mul (1|M0) r9.1<1>:d r9.1<0;1,0>:d r9.0<0;1,0>:uw {I@1}
(W) add (8|M0) r85.0<1>:d r83.0<1;1,0>:d r9.1<0;1,0>:d {I@1}
(W) shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 7:w {I@1}
(W) mul (1|M0) r9.0<1>:d r9.0<0;1,0>:d r6.0<0;1,0>:uw
(W) and (1|M0) r9.1<1>:d r9.7<0;1,0>:d 7:w
(W) shl (1|M0) r9.1<1>:d r9.1<0;1,0>:d 3:w {I@1}
(W) shl (1|M0) r9.6<1>:d r8.1<0;1,0>:d 2:w
(W) add3 (1|M0) r9.0<1>:d r9.0<0;0>:d r9.1<0;0>:d r9.6<0>:d {I@1}
(W) add (8|M0) r85.0<1>:d r85.0<1;1,0>:d r9.0<0;1,0>:d {I@1}
(W) shl (8|M0) r85.0<1>:d r85.0<1;1,0>:d 2:w {I@1}
(W) mov (1|M0) r88.0<1>:d r85.0<0;1,0>:d {I@1}
(W) mov (1|M0) r89.0<1>:d r85.1<0;1,0>:d
(W) mov (1|M0) r90.0<1>:d r85.2<0;1,0>:d
(W) mov (1|M0) r91.0<1>:d r85.3<0;1,0>:d
(W) mov (1|M0) r92.0<1>:d r85.4<0;1,0>:d
(W) mov (1|M0) r93.0<1>:d r85.5<0;1,0>:d
(W) mov (1|M0) r94.0<1>:d r85.6<0;1,0>:d
(W) mov (1|M0) r95.0<1>:d r85.7<0;1,0>:d
(W) add (1|M0) r96.0<1>:d r88.0<0;1,0>:d 256:w {I@7}
(W) add (1|M0) r97.0<1>:d r89.0<0;1,0>:d 256:w
(W) add (1|M0) r98.0<1>:d r90.0<0;1,0>:d 256:w {I@7}
(W) add (1|M0) r99.0<1>:d r91.0<0;1,0>:d 256:w
(W) add (1|M0) r100.0<1>:d r92.0<0;1,0>:d 256:w {I@7}
(W) add (1|M0) r101.0<1>:d r93.0<0;1,0>:d 256:w
(W) add (1|M0) r102.0<1>:d r94.0<0;1,0>:d 256:w {I@7}
(W) add (1|M0) r103.0<1>:d r95.0<0;1,0>:d 256:w
(W) mul (16|M0) r48.0<1>:f r48.0<1;1,0>:f r14.0<0;1,0>:f
(W) mul (16|M0) r50.0<1>:f r50.0<1;1,0>:f r14.1<0;1,0>:f
(W) mul (16|M0) r52.0<1>:f r52.0<1;1,0>:f r14.2<0;1,0>:f
(W) mul (16|M0) r54.0<1>:f r54.0<1;1,0>:f r14.3<0;1,0>:f
(W) mul (16|M0) r56.0<1>:f r56.0<1;1,0>:f r14.4<0;1,0>:f
(W) mul (16|M0) r58.0<1>:f r58.0<1;1,0>:f r14.5<0;1,0>:f
(W) mul (16|M0) r60.0<1>:f r60.0<1;1,0>:f r14.6<0;1,0>:f
(W) mul (16|M0) r62.0<1>:f r62.0<1;1,0>:f r14.7<0;1,0>:f
(W) rnde (16|M0) r48.0<1>:f r48.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r50.0<1>:f r50.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r52.0<1>:f r52.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r54.0<1>:f r54.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r56.0<1>:f r56.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r58.0<1>:f r58.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r60.0<1>:f r60.0<1;1,0>:f {F@7}
(W) rnde (16|M0) r62.0<1>:f r62.0<1;1,0>:f {F@7}
(W) mov (16|M0) r48.0<1>:d r48.0<1;1,0>:f
(W) mov (16|M0) r50.0<1>:d r50.0<1;1,0>:f {F@7}
(W) mov (16|M0) r52.0<1>:d r52.0<1;1,0>:f {F@6}
(W) mov (16|M0) r54.0<1>:d r54.0<1;1,0>:f {F@5}
(W) mov (16|M0) r56.0<1>:d r56.0<1;1,0>:f {F@4}
(W) mov (16|M0) r58.0<1>:d r58.0<1;1,0>:f {F@3}
(W) mov (16|M0) r60.0<1>:d r60.0<1;1,0>:f {F@2}
(W) mov (16|M0) r62.0<1>:d r62.0<1;1,0>:f {F@1}
(W) mov (16|M0) r104.0<1>:ub r48.1<4;1,0>:ub {A@1}
(W) mov (16|M0) r105.0<1>:ub r50.1<4;1,0>:ub
(W) mov (16|M0) r106.0<1>:ub r52.1<4;1,0>:ub
(W) mov (16|M0) r107.0<1>:ub r54.1<4;1,0>:ub
(W) mov (16|M0) r108.0<1>:ub r56.1<4;1,0>:ub
(W) mov (16|M0) r109.0<1>:ub r58.1<4;1,0>:ub
(W) mov (16|M0) r110.0<1>:ub r60.1<4;1,0>:ub
(W) mov (16|M0) r111.0<1>:ub r62.1<4;1,0>:ub
(W) mov (16|M0) r112.0<1>:ub r48.0<4;1,0>:ub
(W) mov (16|M0) r113.0<1>:ub r50.0<4;1,0>:ub
(W) mov (16|M0) r114.0<1>:ub r52.0<4;1,0>:ub
(W) mov (16|M0) r115.0<1>:ub r54.0<4;1,0>:ub
(W) mov (16|M0) r116.0<1>:ub r56.0<4;1,0>:ub
(W) mov (16|M0) r117.0<1>:ub r58.0<4;1,0>:ub
(W) mov (16|M0) r118.0<1>:ub r60.0<4;1,0>:ub
(W) mov (16|M0) r119.0<1>:ub r62.0<4;1,0>:ub {A@1}
        sync.allrd null
(W) send.ugm (1|M0) null r88 r104:1 a0.0 0x2200B504 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) null r89 r105:1 a0.0 0x2200B504 {ExBSO,$1}
(W) send.ugm (1|M0) null r90 r106:1 a0.0 0x2200B504 {ExBSO,$2}
(W) send.ugm (1|M0) null r91 r107:1 a0.0 0x2200B504 {ExBSO,$3}
(W) send.ugm (1|M0) null r92 r108:1 a0.0 0x2200B504 {ExBSO,$4}
(W) send.ugm (1|M0) null r93 r109:1 a0.0 0x2200B504 {ExBSO,$5}
(W) send.ugm (1|M0) null r94 r110:1 a0.0 0x2200B504 {ExBSO,$6}
(W) send.ugm (1|M0) null r95 r111:1 a0.0 0x2200B504 {ExBSO,$7}
(W) send.ugm (1|M0) null r96 r112:1 a0.0 0x2200B504 {ExBSO,$8}
(W) send.ugm (1|M0) null r97 r113:1 a0.0 0x2200B504 {ExBSO,$9}
(W) send.ugm (1|M0) null r98 r114:1 a0.0 0x2200B504 {ExBSO,$10}
(W) send.ugm (1|M0) null r99 r115:1 a0.0 0x2200B504 {ExBSO,$11}
(W) send.ugm (1|M0) null r100 r116:1 a0.0 0x2200B504 {ExBSO,$12}
(W) send.ugm (1|M0) null r101 r117:1 a0.0 0x2200B504 {ExBSO,$13}
(W) send.ugm (1|M0) null r102 r118:1 a0.0 0x2200B504 {ExBSO,$14}
(W) send.ugm (1|M0) null r103 r119:1 a0.0 0x2200B504 {ExBSO,$15}
        sync.allrd null
(W) mov (8|M0) r255.0<1>:ud r2.0<1;1,0>:ud {A@1}
(W) send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
L1040:
(W)     mov (16|M0)              null<1>:ud    0x49ACB31A:ud                             
(W)     mov (16|M0)              null<1>:ud    0x36A4D538:ud                             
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
