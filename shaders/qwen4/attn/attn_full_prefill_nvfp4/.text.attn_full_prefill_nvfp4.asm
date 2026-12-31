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
(W)     mov (8|M0)               r4.0<1>:ud    r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$2.dst}
// attn_full_prefill_nvfp4: full attention of a prompt slice, from query to gated Q16 tiles. One pass over all keys, then one over all
// values, so that the runs of 64 keys merge without their sums ever reaching memory: only the softmax weights do.
// A group is eight tokens of one key head and unpacks each chunk of 64 rows once into SLM as FP16 (exact: a 2-bit mantissa times a
// 4-bit scale). Thread t takes heads 4 (t & 1) .. + 3 of token t / 2, so that both threads of a pair jump alike.
// At most 2,048 visible keys; the dispatch holds a multiple of eight tokens.
// Lane l of a register holds value 32 l + 4 j + c, in register 8 (j / 2) + 2 c + (j & 1) of a head: keys, query, sums and gates.
// r8: thread, half, token, chunks, -, visible keys, -, chunks of the group
// r9: chunk, its first key, live keys in it, pass, last row to unpack, loop, two scratch words
// r10: query bytes, gate bytes, weights bytes, first row this thread unpacks
// r11: peak of four heads, total of four heads; r14: factors; r15: masses; r16-r47: 64 weights a head
        sync.allwr null
(W) mov (8|M0) r2.0<1>:ud r4.0<1;1,0>:ud {A@1}
(W) shr (1|M0) r8.0<1>:ud r1.0<0;1,0>:uw 3:w
(W) and (1|M0) r8.1<1>:ud r8.0<0;1,0>:ud 1:w {I@1}
(W) shr (1|M0) r9.7<1>:ud r8.0<0;1,0>:ud 1:w
(W) shl (1|M0) r9.6<1>:ud r2.6<0;1,0>:ud 3:w
(W) add (1|M0) r8.2<1>:ud r9.6<0;1,0>:ud r9.7<0;1,0>:ud {I@1}
(W) shl (1|M0) r10.3<1>:ud r8.0<0;1,0>:ud 2:w
// The eight tokens' visible keys (r21) and chunks (r22).
(W) mov (8|M0) r20.0<1>:w 0x76543210:v
(W) mov (8|M0) r20.0<1>:ud r20.0<1;1,0>:uw {I@1}
(W) add (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud r9.6<0;1,0>:ud {I@1}
(W) shl (8|M0) r20.0<1>:ud r20.0<1;1,0>:ud 4:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r6.5<0;1,0>:ud
(W) send.ugm (8|M0) r21 r20 null:0 a0.0 0x22100500 {ExBSO,A@1,$3}
(W) add (8|M0) r21.0<1>:d r21.0<1;1,0>:d 1:w {$3.dst}
(W) add (8|M0) r22.0<1>:d r21.0<1;1,0>:d 63:w {I@1}
(W) shr (8|M0) r22.0<1>:ud r22.0<1;1,0>:ud 6:w {I@1}
// This thread's token: element t / 2.
(W) and (1|M0) r9.7<1>:ud r8.0<0;1,0>:ud 14:w
(W) shl (1|M0) r9.7<1>:ud r9.7<0;1,0>:ud 1:w {I@1}
(W) add (1|M0) a0.4<1>:uw r9.14<0;1,0>:uw 672:uw {I@1}
(W) mov (1|M0) r8.5<1>:ud r[a0.4,0]<0;1,0>:ud {A@1}
(W) mov (1|M0) r8.3<1>:ud r[a0.4,32]<0;1,0>:ud {A@1}
// The group unpacks up to its longest token.
(W) sel (4|M0) (ge)f0.0 r22.0<1>:ud r22.0<1;1,0>:ud r22.4<1;1,0>:ud
(W) sel (4|M0) (ge)f0.0 r21.0<1>:ud r21.0<1;1,0>:ud r21.4<1;1,0>:ud
(W) sel (2|M0) (ge)f0.0 r22.0<1>:ud r22.0<1;1,0>:ud r22.2<1;1,0>:ud {I@2}
(W) sel (2|M0) (ge)f0.0 r21.0<1>:ud r21.0<1;1,0>:ud r21.2<1;1,0>:ud {I@2}
(W) sel (1|M0) (ge)f0.0 r8.7<1>:ud r22.0<0;1,0>:ud r22.1<0;1,0>:ud {I@2}
(W) sel (1|M0) (ge)f0.0 r9.4<1>:ud r21.0<0;1,0>:ud r21.1<0;1,0>:ud {I@2}
(W) add (1|M0) r9.4<1>:d r9.4<0;1,0>:d -1:w {I@1}
// First of the thread's four heads: (token * key heads + key head) * 8 + 4 half. Its weights: 33 KB a thread.
(W) mul (1|M0) r9.6<1>:d r8.2<0;1,0>:d r5.12<0;1,0>:uw
(W) add (1|M0) r9.6<1>:d r9.6<0;1,0>:d r2.1<0;1,0>:d {I@1}
(W) shl (1|M0) r9.6<1>:d r9.6<0;1,0>:d 1:w {I@1}
(W) add (1|M0) r9.6<1>:d r9.6<0;1,0>:d r8.1<0;1,0>:d {I@1}
(W) shl (1|M0) r10.0<1>:d r9.6<0;1,0>:d 12:w {I@1}
(W) shl (1|M0) r10.1<1>:d r9.6<0;1,0>:d 13:w
(W) add (1|M0) r10.1<1>:d r10.1<0;1,0>:d 1024:w {I@1}
(W) mul (1|M0) r10.2<1>:d r9.6<0;1,0>:d 0x8400:uw
// Byte offsets of values 32 l + 4 j in a head's row, sixteen a register pair: j = 0 and 1 in r244, then 2 and 3, 4 and 5, 6 and 7.
(W) mov (8|M0) r244.0<1>:w 0x76543210:v
(W) mov (8|M0) r244.0<1>:ud r244.0<1;1,0>:uw {I@1}
(W) shl (8|M0) r244.0<1>:ud r244.0<1;1,0>:ud 7:w {I@1}
(W) add (8|M0) r245.0<1>:ud r244.0<1;1,0>:ud 16:w {I@1}
(W) add (16|M0) r246.0<1>:ud r244.0<1;1,0>:ud 32:w {I@1}
(W) add (16|M0) r248.0<1>:ud r244.0<1;1,0>:ud 64:w
(W) add (16|M0) r250.0<1>:ud r244.0<1;1,0>:ud 96:w
// The query of four heads, r64-r191.
(W) mov (1|M0) a0.0<1>:ud r6.1<0;1,0>:ud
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
// The query times 2^8 for the key pass; the value pass reuses these registers for its sums.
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
(W) mov (1|M0) r9.0<1>:d 0:w {A@1}
(W) mov (1|M0) r9.3<1>:d 0:w {A@1}
LChunk:
        sync.allwr null
        sync.allrd null
(W) shl (1|M0) r9.1<1>:d r9.0<0;1,0>:d 6:w {A@1}
(W) add (1|M0) r9.2<1>:d r8.5<0;1,0>:d -r9.1<0;1,0>:d {I@1}
(W) sel (1|M0) (lt)f0.0 r9.2<1>:d r9.2<0;1,0>:d 64:w {I@1}
// Pass 0 unpacks and uses the keys, pass 1 the values. Each thread unpacks four rows.
(W) cmp (1|M0) (eq)f0.1 null<1>:d r9.3<0;1,0>:d 0:w
(W&f0.1) sel (1|M0) r13.4<1>:ud r6.3<0;1,0>:ud r6.4<0;1,0>:ud {I@1}
(W) mov (1|M0) r9.5<1>:d 0:w
(W) add (1|M0) r9.7<1>:d r10.3<0;1,0>:d r9.1<0;1,0>:d
(W) sel (1|M0) (lt)f0.0 r9.7<1>:d r9.7<0;1,0>:d r9.4<0;1,0>:d {I@1}
(W) mul (1|M0) r9.7<1>:d r9.7<0;1,0>:d r5.12<0;1,0>:uw {I@1}
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d r2.1<0;1,0>:d {I@1}
(W) mul (1|M0) r242.0<1>:d r9.7<0;1,0>:d 144:w {I@1}
(W) add (1|M0) r243.0<1>:d r242.0<0;1,0>:d 128:w {I@1}
(W) mov (1|M0) a0.0<1>:ud r13.4<0;1,0>:ud
(W) send.ugm (1|M0) r228 r242 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W) send.ugm (1|M0) r232 r243 null:0 a0.0 0x2210B500 {ExBSO,A@1,$3}
LRow:
(W) add (1|M0) r9.7<1>:d r10.3<0;1,0>:d r9.5<0;1,0>:d {A@1}
(W) shl (1|M0) r13.0<1>:d r9.7<0;1,0>:d 9:w {A@1}
        sync.allwr ($2,$3)
// The word at 8 l + j holds the four codes of lane l, group j. Two groups a register.
(W) mov (4|M0) r233.0<1>:uw r228.0<8;1,0>:uw
(W) mov (4|M0) r233.4<1>:uw r230.0<8;1,0>:uw
(W) mov (4|M0) r233.8<1>:uw r228.1<8;1,0>:uw
(W) mov (4|M0) r233.12<1>:uw r230.1<8;1,0>:uw
(W) mov (4|M0) r234.0<1>:uw r228.2<8;1,0>:uw
(W) mov (4|M0) r234.4<1>:uw r230.2<8;1,0>:uw
(W) mov (4|M0) r234.8<1>:uw r228.3<8;1,0>:uw
(W) mov (4|M0) r234.12<1>:uw r230.3<8;1,0>:uw
(W) mov (4|M0) r235.0<1>:uw r228.4<8;1,0>:uw
(W) mov (4|M0) r235.4<1>:uw r230.4<8;1,0>:uw
(W) mov (4|M0) r235.8<1>:uw r228.5<8;1,0>:uw
(W) mov (4|M0) r235.12<1>:uw r230.5<8;1,0>:uw
(W) mov (4|M0) r236.0<1>:uw r228.6<8;1,0>:uw
(W) mov (4|M0) r236.4<1>:uw r230.6<8;1,0>:uw
(W) mov (4|M0) r236.8<1>:uw r228.7<8;1,0>:uw
(W) mov (4|M0) r236.12<1>:uw r230.7<8;1,0>:uw
// Scale 2 l + j / 4: the byte is an FP16 value 2^8 too small; 127 is NaN.
(W) mov (16|M0) r237.0<1>:uw r232.0<0;8,2>:ub
(W) mov (16|M0) r238.0<1>:uw r232.1<0;8,2>:ub
// The next row, into the same registers; none after the fourth.
(W) add3 (1|M0) r9.7<1>:d r10.3<0;0>:d r9.5<0;0>:d 1:w {A@1}
(W) cmp (1|M0) (ge)f0.0 null<1>:d r9.5<0;1,0>:d 3:w {A@1}
(W&f0.0) jmpi LAsked
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d r9.1<0;1,0>:d {A@1}
(W) sel (1|M0) (lt)f0.0 r9.7<1>:d r9.7<0;1,0>:d r9.4<0;1,0>:d {I@1}
(W) mul (1|M0) r9.7<1>:d r9.7<0;1,0>:d r5.12<0;1,0>:uw {I@1}
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d r2.1<0;1,0>:d {A@1}
        sync.allrd ($2,$3)
(W) mul (1|M0) r242.0<1>:d r9.7<0;1,0>:d 144:w {A@1}
(W) add (1|M0) r243.0<1>:d r242.0<0;1,0>:d 128:w {I@1}
(W) send.ugm (1|M0) r228 r242 null:0 a0.0 0x2240E500 {ExBSO,A@1,$2}
(W) send.ugm (1|M0) r232 r243 null:0 a0.0 0x2210B500 {ExBSO,A@1,$3}
LAsked:
        sync.nop null {A@1}
(W) shl (16|M0) r237.0<1>:uw r237.0<1;1,0>:uw 7:w {I@2}
(W) shl (16|M0) r238.0<1>:uw r238.0<1;1,0>:uw 7:w {I@2}
(W) cmp (16|M0) (eq)f0.0 null<1>:uw r237.0<1;1,0>:uw 0x3F80:uw {I@2}
(W) cmp (16|M0) (eq)f1.0 null<1>:uw r238.0<1;1,0>:uw 0x3F80:uw {I@2}
// The scales are kept 2^14 times too large (at most 448 * 2^6), so that one multiply a code does. Keys and values come
// out 2^8 too small, which the factor of 2^8 on the query and on the weights makes up: the same products, exactly.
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
(W) shl (16|M0) r240.0<1>:uw r233.0<1;1,0>:uw 8:w
(W) shl (16|M0) r241.0<1>:uw r233.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r48.0<1>:uw r48.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r49.0<1>:uw r49.0<1;0>:uw r240.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r50.0<1>:uw r50.0<1;0>:uw r241.0<1;0>:uw 0x8000:uw {I@3}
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
(W) shl (16|M0) r240.0<1>:uw r234.0<1;1,0>:uw 8:w
(W) shl (16|M0) r241.0<1>:uw r234.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r52.0<1>:uw r52.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r53.0<1>:uw r53.0<1;0>:uw r240.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r54.0<1>:uw r54.0<1;0>:uw r241.0<1;0>:uw 0x8000:uw {I@3}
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
(W) shl (16|M0) r240.0<1>:uw r235.0<1;1,0>:uw 8:w
(W) shl (16|M0) r241.0<1>:uw r235.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r56.0<1>:uw r56.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r57.0<1>:uw r57.0<1;0>:uw r240.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r58.0<1>:uw r58.0<1;0>:uw r241.0<1;0>:uw 0x8000:uw {I@3}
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
(W) shl (16|M0) r240.0<1>:uw r236.0<1;1,0>:uw 8:w
(W) shl (16|M0) r241.0<1>:uw r236.0<1;1,0>:uw 4:w
(W) bfn.0xCA (16|M0) r60.0<1>:uw r60.0<1;0>:uw r239.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r61.0<1>:uw r61.0<1;0>:uw r240.0<1;0>:uw 0x8000:uw {I@3}
(W) bfn.0xCA (16|M0) r62.0<1>:uw r62.0<1;0>:uw r241.0<1;0>:uw 0x8000:uw {I@3}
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
(W) cmp (1|M0) (ne)f0.1 null<1>:d r9.3<0;1,0>:d 0:w {A@1}
(W&f0.1) jmpi LGather
// A key row goes to SLM whole: 512 bytes a key.
(W) add (1|M0) r12.0<1>:d r13.0<0;1,0>:d 256:w {A@1}
(W) send.slm (1|M0) null r13 r48:8 0x0 0x0200F504 {A@1,$6}
(W) send.slm (1|M0) null r12 r56:8 0x0 0x0200F504 {A@1,$7}
        sync.allrd ($2,$3,$6,$7)
(W) jmpi LRowDone
// Value rows are collected so that register n of the four rows lies together: n 0-7 in r196-r227, 8-15 in r16-r47.
LGather:
(W) shl (1|M0) r9.7<1>:d r9.5<0;1,0>:d 5:w {A@1}
(W) add (1|M0) a0.4<1>:uw r9.14<0;1,0>:uw 6272:uw {I@1}
(W) add (1|M0) a0.5<1>:uw r9.14<0;1,0>:uw 6784:uw
(W) add (1|M0) a0.6<1>:uw r9.14<0;1,0>:uw 512:uw
(W) add (1|M0) a0.7<1>:uw r9.14<0;1,0>:uw 1024:uw
(W) mov (8|M0) r[a0.4,0]<1>:ud r48.0<1;1,0>:ud {A@1}
(W) mov (8|M0) r[a0.4,128]<1>:ud r49.0<1;1,0>:ud
(W) mov (8|M0) r[a0.4,256]<1>:ud r50.0<1;1,0>:ud
(W) mov (8|M0) r[a0.4,384]<1>:ud r51.0<1;1,0>:ud
(W) mov (8|M0) r[a0.5,0]<1>:ud r52.0<1;1,0>:ud
(W) mov (8|M0) r[a0.5,128]<1>:ud r53.0<1;1,0>:ud
(W) mov (8|M0) r[a0.5,256]<1>:ud r54.0<1;1,0>:ud
(W) mov (8|M0) r[a0.5,384]<1>:ud r55.0<1;1,0>:ud
(W) mov (8|M0) r[a0.6,0]<1>:ud r56.0<1;1,0>:ud
(W) mov (8|M0) r[a0.6,128]<1>:ud r57.0<1;1,0>:ud
(W) mov (8|M0) r[a0.6,256]<1>:ud r58.0<1;1,0>:ud
(W) mov (8|M0) r[a0.6,384]<1>:ud r59.0<1;1,0>:ud
(W) mov (8|M0) r[a0.7,0]<1>:ud r60.0<1;1,0>:ud
(W) mov (8|M0) r[a0.7,128]<1>:ud r61.0<1;1,0>:ud
(W) mov (8|M0) r[a0.7,256]<1>:ud r62.0<1;1,0>:ud
(W) mov (8|M0) r[a0.7,384]<1>:ud r63.0<1;1,0>:ud
        sync.allrd ($2,$3)
LRowDone:
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 4:w {A@1}
(W&f0.0) jmpi LRow
(W) cmp (1|M0) (eq)f0.1 null<1>:d r9.3<0;1,0>:d 0:w {A@1}
(W&f0.1) jmpi LUnpacked
// Values in SLM: 2 KB for each block of sixteen channels, 32 bytes a row in it. This thread's rows start 128 t bytes into a block.
(W) shl (1|M0) r228.0<1>:d r8.0<0;1,0>:d 7:w {A@1}
(W) add (1|M0) r229.0<1>:d r228.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r230.0<1>:d r229.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r231.0<1>:d r230.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r232.0<1>:d r231.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r233.0<1>:d r232.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r234.0<1>:d r233.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r235.0<1>:d r234.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r236.0<1>:d r235.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r237.0<1>:d r236.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r238.0<1>:d r237.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r239.0<1>:d r238.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r240.0<1>:d r239.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r241.0<1>:d r240.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r242.0<1>:d r241.0<0;1,0>:d 2048:w {I@1}
(W) add (1|M0) r243.0<1>:d r242.0<0;1,0>:d 2048:w {I@1}
(W) send.slm (1|M0) null r228 r196:4 0x0 0x0200E504 {A@1,$0}
(W) send.slm (1|M0) null r229 r200:4 0x0 0x0200E504 {$1}
(W) send.slm (1|M0) null r230 r204:4 0x0 0x0200E504 {$2}
(W) send.slm (1|M0) null r231 r208:4 0x0 0x0200E504 {$3}
(W) send.slm (1|M0) null r232 r212:4 0x0 0x0200E504 {$4}
(W) send.slm (1|M0) null r233 r216:4 0x0 0x0200E504 {$5}
(W) send.slm (1|M0) null r234 r220:4 0x0 0x0200E504 {$6}
(W) send.slm (1|M0) null r235 r224:4 0x0 0x0200E504 {$7}
(W) send.slm (1|M0) null r236 r16:4 0x0 0x0200E504 {$8}
(W) send.slm (1|M0) null r237 r20:4 0x0 0x0200E504 {$9}
(W) send.slm (1|M0) null r238 r24:4 0x0 0x0200E504 {$10}
(W) send.slm (1|M0) null r239 r28:4 0x0 0x0200E504 {$11}
(W) send.slm (1|M0) null r240 r32:4 0x0 0x0200E504 {$12}
(W) send.slm (1|M0) null r241 r36:4 0x0 0x0200E504 {$13}
(W) send.slm (1|M0) null r242 r40:4 0x0 0x0200E504 {$14}
(W) send.slm (1|M0) null r243 r44:4 0x0 0x0200E504 {$15}
        sync.allrd null
// The chunk's weights and factors, on their way while the group waits. Past the token's last chunk they are not used.
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud {A@1}
(W) shl (1|M0) r9.7<1>:d r9.0<0;1,0>:d 10:w
(W) add (1|M0) r228.0<1>:d r10.2<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) add (1|M0) r229.0<1>:d r228.0<0;1,0>:d 256:w {I@1}
(W) add (1|M0) r230.0<1>:d r228.0<0;1,0>:d 512:w
(W) add (1|M0) r231.0<1>:d r228.0<0;1,0>:d 768:w
(W) shl (1|M0) r9.7<1>:d r9.0<0;1,0>:d 5:w
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d 0x8000:uw {I@1}
(W) add (1|M0) r232.0<1>:d r10.2<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) send.ugm (1|M0) r16 r228 null:0 a0.0 0x2280F500 {ExBSO,A@1,$1}
(W) send.ugm (1|M0) r24 r229 null:0 a0.0 0x2280F500 {ExBSO,$2}
(W) send.ugm (1|M0) r32 r230 null:0 a0.0 0x2280F500 {ExBSO,$3}
(W) send.ugm (1|M0) r40 r231 null:0 a0.0 0x2280F500 {ExBSO,$4}
(W) send.ugm (1|M0) r14 r232 null:0 a0.0 0x2210C500 {ExBSO,$5}
LUnpacked:
(W) send.slm (1|M0) r3 r2 null:0 0x0 0x0210001F {A@1,$15}
(W) mov (8|M0) null<1>:ud r3.0<1;1,0>:ud {$15.dst}
(W) mov (1|M0) r3.2<1>:ud 0x0:ud
(W) mov (2|M0) r3.10<1>:ub r2.11<0;1,0>:ub
(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$14}
(W) sync.bar null
        sync.allrd null
// A shorter token has no such chunk; both threads of a pair hold the same token.
(W) cmp (1|M0) (ge)f0.0 null<1>:ud r9.0<0;1,0>:ud r8.3<0;1,0>:ud {A@1}
(W&f0.0) jmpi LPhaseDone
(W) cmp (1|M0) (ne)f0.0 null<1>:d r9.3<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LValues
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
(W) mov (1|M0) a0.4<1>:uw 512:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 768:uw
(W) mov (1|M0) a0.6<1>:uw 1024:uw
(W) mov (1|M0) a0.7<1>:uw 1280:uw
(W) mov (1|M0) r9.5<1>:d 0:w
(W) mov (1|M0) r12.0<1>:d 0:w
(W) mov (1|M0) r13.0<1>:d 256:w
(W) send.slm (1|M0) r48 r12 null:0 0x0 0x0280F500 {A@1,$0}
(W) send.slm (1|M0) r56 r13 null:0 0x0 0x0280F500 {A@1,$1}
LKey:
(W) mov (16|M0) r196.0<1>:f r48.0<1;1,0>:hf {$0.dst}
(W) mov (16|M0) r198.0<1>:f r49.0<1;1,0>:hf
(W) mov (16|M0) r200.0<1>:f r50.0<1;1,0>:hf
(W) mov (16|M0) r202.0<1>:f r51.0<1;1,0>:hf
(W) mov (16|M0) r204.0<1>:f r52.0<1;1,0>:hf
(W) mov (16|M0) r206.0<1>:f r53.0<1;1,0>:hf
(W) mov (16|M0) r208.0<1>:f r54.0<1;1,0>:hf
(W) mov (16|M0) r210.0<1>:f r55.0<1;1,0>:hf
(W) mov (16|M0) r212.0<1>:f r56.0<1;1,0>:hf {$1.dst}
(W) mov (16|M0) r214.0<1>:f r57.0<1;1,0>:hf
(W) mov (16|M0) r216.0<1>:f r58.0<1;1,0>:hf
(W) mov (16|M0) r218.0<1>:f r59.0<1;1,0>:hf
(W) mov (16|M0) r220.0<1>:f r60.0<1;1,0>:hf
(W) mov (16|M0) r222.0<1>:f r61.0<1;1,0>:hf
(W) mov (16|M0) r224.0<1>:f r62.0<1;1,0>:hf
(W) mov (16|M0) r226.0<1>:f r63.0<1;1,0>:hf
// Load the next key into the same registers (after the last one, the last row again).
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) sel (1|M0) (lt)f0.0 r9.7<1>:d r9.5<0;1,0>:d 63:w {I@1}
        sync.allrd ($0,$1)
(W) shl (1|M0) r12.0<1>:d r9.7<0;1,0>:d 9:w {I@1}
(W) add (1|M0) r13.0<1>:d r12.0<0;1,0>:d 256:w {I@1}
(W) send.slm (1|M0) r48 r12 null:0 0x0 0x0280F500 {A@1,$0}
(W) send.slm (1|M0) r56 r13 null:0 0x0 0x0280F500 {A@1,$1}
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
// Softmax inside the chunk, a head at a time: a0.4 its coefficients, a0.5 its peak in r11 (total 16 bytes on).
(W) mov (1|M0) a0.4<1>:uw 512:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 352:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LHead:
// The 64 scores sit in r229-r236. From an odd register the two halves of a 16-lane one lie in different bank pairs.
(W) mul (16|M0) r229.0<1>:f r[a0.4,0]<1;1,0>:f 0.0625:f {A@1}
(W) mul (16|M0) r231.0<1>:f r[a0.4,64]<1;1,0>:f 0.0625:f
(W) mul (16|M0) r233.0<1>:f r[a0.4,128]<1;1,0>:f 0.0625:f
(W) mul (16|M0) r235.0<1>:f r[a0.4,192]<1;1,0>:f 0.0625:f
// Paired (1st, 3rd) and (2nd, 4th): the first and last operand of the maximum stay where they were.
(W) sel (16|M0) (ge)f0.0 r237.0<1>:f r229.0<1;1,0>:f r233.0<1;1,0>:f {F@2}
(W) sel (16|M0) (ge)f0.0 r240.0<1>:f r231.0<1;1,0>:f r235.0<1;1,0>:f {F@2}
(W) sel (16|M0) (ge)f0.0 r237.0<1>:f r237.0<1;1,0>:f r240.0<1;1,0>:f {F@1}
(W) sel (8|M0) (ge)f0.0 r237.0<1>:f r237.0<1;1,0>:f r238.0<1;1,0>:f {F@1}
// An integer mov brings the upper half down: a float instruction reads a source at .4 or .2 from .0 when it writes to .0.
(W) mov (4|M0) r240.0<1>:ud r237.4<1;1,0>:ud {F@1}
(W) sel (4|M0) (ge)f0.0 r237.0<1>:f r237.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) mov (2|M0) r240.0<1>:ud r237.2<1;1,0>:ud {F@1}
(W) sel (2|M0) (ge)f0.0 r237.0<1>:f r237.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) sel (1|M0) (ge)f0.0 r241.0<1>:f r237.0<0;1,0>:f r237.1<0;1,0>:f {A@1}
(W) add (16|M0) r229.0<1>:f r229.0<1;1,0>:f -r241.0<0;1,0>:f {F@1}
(W) add (16|M0) r231.0<1>:f r231.0<1;1,0>:f -r241.0<0;1,0>:f
(W) add (16|M0) r233.0<1>:f r233.0<1;1,0>:f -r241.0<0;1,0>:f
(W) add (16|M0) r235.0<1>:f r235.0<1;1,0>:f -r241.0<0;1,0>:f
(W) mul (16|M0) r229.0<1>:f r229.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r231.0<1>:f r231.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r233.0<1>:f r233.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
(W) mul (16|M0) r235.0<1>:f r235.0<1;1,0>:f 0x3FB8AA3B:f {F@4}
        sync.nop null {A@1}
(W) math.exp (8|M0) r229.0<1>:f r229.0<1;1,0>:f {$3}
(W) math.exp (8|M0) r230.0<1>:f r230.0<1;1,0>:f {$4}
(W) math.exp (8|M0) r231.0<1>:f r231.0<1;1,0>:f {$5}
(W) math.exp (8|M0) r232.0<1>:f r232.0<1;1,0>:f {$6}
(W) math.exp (8|M0) r233.0<1>:f r233.0<1;1,0>:f {$7}
(W) math.exp (8|M0) r234.0<1>:f r234.0<1;1,0>:f {$8}
(W) math.exp (8|M0) r235.0<1>:f r235.0<1;1,0>:f {$9}
(W) math.exp (8|M0) r236.0<1>:f r236.0<1;1,0>:f {$10}
        sync.allwr null
(W) add (8|M0) r239.0<1>:f r229.0<1;1,0>:f r230.0<1;1,0>:f
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r231.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r232.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r233.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r234.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r235.0<1;1,0>:f {F@1}
(W) add (8|M0) r239.0<1>:f r239.0<1;1,0>:f r236.0<1;1,0>:f {F@1}
(W) mov (4|M0) r240.0<1>:ud r239.4<1;1,0>:ud {A@1}
(W) add (4|M0) r239.0<1>:f r239.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) mov (2|M0) r240.0<1>:ud r239.2<1;1,0>:ud {F@1}
(W) add (2|M0) r239.0<1>:f r239.0<1;1,0>:f r240.0<1;1,0>:f {I@1}
(W) add (1|M0) r239.0<1>:f r239.0<0;1,0>:f r239.1<0;1,0>:f {F@1}
(W) mov (1|M0) r[a0.5,0]<1>:f r241.0<0;1,0>:f {A@1}
(W) mov (1|M0) r[a0.5,16]<1>:f r239.0<0;1,0>:f {A@1}
(W) mov (16|M0) r[a0.4,0]<1>:ud r229.0<1;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.4,64]<1>:ud r231.0<1;1,0>:ud
(W) mov (16|M0) r[a0.4,128]<1>:ud r233.0<1;1,0>:ud
(W) mov (16|M0) r[a0.4,192]<1>:ud r235.0<1;1,0>:ud
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 256:uw
(W) add (1|M0) a0.5<1>:uw a0.5<0;1,0>:uw 4:uw {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 4:w {A@1}
(W&f0.0) jmpi LHead
// Keep the 4 x 64 weights, and the chunk's peaks and totals behind the last chunk's weights.
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud {A@1}
(W) shl (1|M0) r9.7<1>:d r9.0<0;1,0>:d 10:w
(W) add (1|M0) r228.0<1>:d r10.2<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) add (1|M0) r229.0<1>:d r228.0<0;1,0>:d 256:w {I@1}
(W) add (1|M0) r230.0<1>:d r228.0<0;1,0>:d 512:w
(W) add (1|M0) r231.0<1>:d r228.0<0;1,0>:d 768:w
(W) shl (1|M0) r9.7<1>:d r9.0<0;1,0>:d 5:w
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d 0x8000:uw {I@1}
(W) add (1|M0) r232.0<1>:d r10.2<0;1,0>:d r9.7<0;1,0>:d {I@1}
(W) send.ugm (1|M0) null r228 r16:8 a0.0 0x2200F504 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) null r229 r24:8 a0.0 0x2200F504 {ExBSO,$1}
(W) send.ugm (1|M0) null r230 r32:8 a0.0 0x2200F504 {ExBSO,$2}
(W) send.ugm (1|M0) null r231 r40:8 a0.0 0x2200F504 {ExBSO,$3}
(W) send.ugm (1|M0) null r232 r11:1 a0.0 0x2200C504 {ExBSO,$4}
        sync.allrd null
(W) jmpi LPhaseDone
// The value sums of a chunk, sixteen channels of four heads at a time in acc0-acc7; then times the chunk's factor into r64-r191.
// A weight past the visible keys is 0. r12: SLM address of the next eight rows, start of the next block.
LValues:
        sync.allwr null
// The weights times 2^8, as the values are 2^8 too small.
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
(W) add (1|M0) r9.6<1>:d r9.2<0;1,0>:d 7:w {A@1}
(W) shr (1|M0) r9.6<1>:ud r9.6<0;1,0>:ud 3:w {I@1}
(W) mov (1|M0) a0.8<1>:uw 2048:uw
(W) mov (1|M0) a0.9<1>:uw 3072:uw
(W) mov (1|M0) a0.10<1>:uw 4096:uw
(W) mov (1|M0) a0.11<1>:uw 5120:uw
(W) mov (1|M0) r9.7<1>:d 0:w
(W) mov (1|M0) r12.0<1>:d 0:w
(W) mov (1|M0) r12.1<1>:d 2048:w
(W) send.slm (1|M0) r48 r12 null:0 0x0 0x0280F500 {A@1,$0}
LBlock:
(W) mov (1|M0) a0.4<1>:uw 512:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 768:uw
(W) mov (1|M0) a0.6<1>:uw 1024:uw
(W) mov (1|M0) a0.7<1>:uw 1280:uw
(W) mov (1|M0) r9.5<1>:d 0:w
(W) mov (8|M0) acc0.0<1>:f 0x0:f
(W) mov (8|M0) acc1.0<1>:f 0x0:f
(W) mov (8|M0) acc2.0<1>:f 0x0:f
(W) mov (8|M0) acc3.0<1>:f 0x0:f
(W) mov (8|M0) acc4.0<1>:f 0x0:f
(W) mov (8|M0) acc5.0<1>:f 0x0:f
(W) mov (8|M0) acc6.0<1>:f 0x0:f
(W) mov (8|M0) acc7.0<1>:f 0x0:f
LGroup:
(W) mov (8|M0) r212.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
(W) mov (8|M0) r213.0<1>:ud r[a0.5]<1;1,0>:ud
(W) mov (8|M0) r214.0<1>:ud r[a0.6]<1;1,0>:ud
(W) mov (8|M0) r215.0<1>:ud r[a0.7]<1;1,0>:ud
(W) mov (16|M0) r196.0<1>:f r48.0<1;1,0>:hf {$0.dst}
(W) mov (16|M0) r198.0<1>:f r49.0<1;1,0>:hf
(W) mov (16|M0) r200.0<1>:f r50.0<1;1,0>:hf
(W) mov (16|M0) r202.0<1>:f r51.0<1;1,0>:hf
(W) mov (16|M0) r204.0<1>:f r52.0<1;1,0>:hf
(W) mov (16|M0) r206.0<1>:f r53.0<1;1,0>:hf
(W) mov (16|M0) r208.0<1>:f r54.0<1;1,0>:hf
(W) mov (16|M0) r210.0<1>:f r55.0<1;1,0>:hf
// Load ahead: the next eight rows, or the next block's first (after the last block, the last rows again).
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) add (1|M0) r13.0<1>:d r12.0<0;1,0>:d 256:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r9.6<0;1,0>:d {I@2}
(W&f0.0) sel (1|M0) r13.0<1>:d r13.0<0;1,0>:d r12.1<0;1,0>:d {I@1}
        sync.allrd ($0)
(W) sel (1|M0) (lt)f1.0 r12.0<1>:d r13.0<0;1,0>:d 32512:w {I@1}
(W) send.slm (1|M0) r48 r12 null:0 0x0 0x0280F500 {A@1,$0}
(W) mad (8|M0) acc0.0<1>:f acc0.0<1;0>:f r196.0<1;0>:f r212.0<0>:f
(W) mad (8|M0) acc1.0<1>:f acc1.0<1;0>:f r197.0<1;0>:f r212.0<0>:f
(W) mad (8|M0) acc2.0<1>:f acc2.0<1;0>:f r196.0<1;0>:f r213.0<0>:f
(W) mad (8|M0) acc3.0<1>:f acc3.0<1;0>:f r197.0<1;0>:f r213.0<0>:f
(W) mad (8|M0) acc4.0<1>:f acc4.0<1;0>:f r196.0<1;0>:f r214.0<0>:f
(W) mad (8|M0) acc5.0<1>:f acc5.0<1;0>:f r197.0<1;0>:f r214.0<0>:f
(W) mad (8|M0) acc6.0<1>:f acc6.0<1;0>:f r196.0<1;0>:f r215.0<0>:f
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
(W) add (4|M0) a0.4<1>:uw a0.4<1;1,0>:uw 32:uw {A@1}
(W&f0.0) jmpi LGroup
(W) mov (16|M0) r196.0<1>:ud r[a0.8]<1;1,0>:ud {A@1}
(W) mov (16|M0) r198.0<1>:ud r[a0.9]<1;1,0>:ud
(W) mov (16|M0) r200.0<1>:ud r[a0.10]<1;1,0>:ud
(W) mov (16|M0) r202.0<1>:ud r[a0.11]<1;1,0>:ud
(W) mad (8|M0) r196.0<1>:f r196.0<1;0>:f acc0.0<1;0>:f r14.0<0>:f {I@4}
(W) mad (8|M0) r197.0<1>:f r197.0<1;0>:f acc1.0<1;0>:f r14.0<0>:f
(W) mad (8|M0) r198.0<1>:f r198.0<1;0>:f acc2.0<1;0>:f r14.1<0>:f {I@3}
(W) mad (8|M0) r199.0<1>:f r199.0<1;0>:f acc3.0<1;0>:f r14.1<0>:f
(W) mad (8|M0) r200.0<1>:f r200.0<1;0>:f acc4.0<1;0>:f r14.2<0>:f {I@2}
(W) mad (8|M0) r201.0<1>:f r201.0<1;0>:f acc5.0<1;0>:f r14.2<0>:f
(W) mad (8|M0) r202.0<1>:f r202.0<1;0>:f acc6.0<1;0>:f r14.3<0>:f {I@1}
(W) mad (8|M0) r203.0<1>:f r203.0<1;0>:f acc7.0<1;0>:f r14.3<0>:f
(W) mov (16|M0) r[a0.8]<1>:ud r196.0<1;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.9]<1>:ud r198.0<1;1,0>:ud
(W) mov (16|M0) r[a0.10]<1>:ud r200.0<1;1,0>:ud
(W) mov (16|M0) r[a0.11]<1>:ud r202.0<1;1,0>:ud
(W) add (4|M0) a0.8<1>:uw a0.8<1;1,0>:uw 64:uw
(W) add (1|M0) r9.7<1>:d r9.7<0;1,0>:d 1:w {A@1}
        sync.allrd ($0)
(W) add (1|M0) r12.1<1>:d r12.1<0;1,0>:d 2048:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.7<0;1,0>:d 16:w {A@1}
(W&f0.0) jmpi LBlock
        sync.allwr null
LPhaseDone:
// Nobody unpacks over the rows before all threads have used them.
(W) send.slm (1|M0) r3 r2 null:0 0x0 0x0210001F {A@1,$15}
(W) mov (8|M0) null<1>:ud r3.0<1;1,0>:ud {$15.dst}
(W) mov (1|M0) r3.2<1>:ud 0x0:ud
(W) mov (2|M0) r3.10<1>:ub r2.11<0;1,0>:ub
(W) send.gtwy (1|M0) null r3 null:0 0x0 0x02000004 {A@1,$14}
(W) sync.bar null
        sync.allrd null
(W) add (1|M0) r9.0<1>:d r9.0<0;1,0>:d 1:w {A@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:ud r9.0<0;1,0>:ud r8.7<0;1,0>:ud {A@1}
(W&f0.0) jmpi LChunk
(W) cmp (1|M0) (ne)f0.0 null<1>:d r9.3<0;1,0>:d 0:w {A@1}
(W&f0.0) jmpi LFinish
// All peaks are known: r11 the highest, r14 a chunk's factor, exp of its distance to it, r15 the mass, chunk by chunk.
        sync.allwr null
(W) mov (1|M0) a0.0<1>:ud r6.6<0;1,0>:ud {A@1}
(W) add (1|M0) r228.0<1>:d r10.2<0;1,0>:d 0x8000:uw
(W) add (1|M0) r229.0<1>:d r228.0<0;1,0>:d 256:w {I@1}
(W) add (1|M0) r230.0<1>:d r228.0<0;1,0>:d 512:w
(W) add (1|M0) r231.0<1>:d r228.0<0;1,0>:d 768:w
(W) send.ugm (1|M0) r196 r228 null:0 a0.0 0x2280F500 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) r204 r229 null:0 a0.0 0x2280F500 {ExBSO,$1}
(W) send.ugm (1|M0) r212 r230 null:0 a0.0 0x2280F500 {ExBSO,$2}
(W) send.ugm (1|M0) r220 r231 null:0 a0.0 0x2280F500 {ExBSO,$3}
        sync.allwr null
        sync.allrd null
(W) mov (4|M0) r11.0<1>:ud 0xFF800000:ud {A@1}
(W) mov (1|M0) a0.4<1>:uw 6272:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LPeak:
(W) mov (4|M0) r13.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
(W) sel (4|M0) (ge)f0.0 r11.0<1>:f r11.0<1;1,0>:f r13.0<1;1,0>:f {I@1}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 32:uw
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LPeak
(W) mov (8|M0) r15.0<1>:ud 0x0:ud {A@1}
(W) mov (1|M0) a0.4<1>:uw 6272:uw
(W) mov (1|M0) r9.5<1>:d 0:w {A@1}
LFactor:
(W) mov (4|M0) r13.0<1>:ud r[a0.4]<1;1,0>:ud {A@1}
// The factor is in r48: r14 is in the bank pair of the running mass r15.
(W) add (4|M0) r48.0<1>:f r13.0<1;1,0>:f -r11.0<1;1,0>:f {I@1}
(W) mul (4|M0) r48.0<1>:f r48.0<1;1,0>:f 0x3FB8AA3B:f {A@1}
        sync.nop null {A@1}
(W) math.exp (4|M0) r48.0<1>:f r48.0<1;1,0>:f {$4}
        sync.allwr ($4)
(W) mov (4|M0) r13.0<1>:ud r[a0.4,16]<1;1,0>:ud {A@1}
(W) mad (4|M0) r15.0<1>:f r15.0<1;0>:f r13.0<1;0>:f r48.0<1>:f {I@1}
(W) mov (4|M0) r[a0.4]<1>:ud r48.0<1;1,0>:ud {A@1}
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 32:uw
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d r8.3<0;1,0>:d {A@1}
(W&f0.0) jmpi LFactor
(W) send.ugm (1|M0) null r228 r196:8 a0.0 0x2200F504 {ExBSO,A@1,$0}
(W) send.ugm (1|M0) null r229 r204:8 a0.0 0x2200F504 {ExBSO,$1}
(W) send.ugm (1|M0) null r230 r212:8 a0.0 0x2200F504 {ExBSO,$2}
(W) send.ugm (1|M0) null r231 r220:8 a0.0 0x2200F504 {ExBSO,$3}
        sync.allrd null
(W) mov (1|M0) a0.4<1>:uw 2048:uw {A@1}
LZero:
(W) mov (16|M0) r[a0.4,0]<1>:ud 0x0:ud {A@1}
(W) mov (16|M0) r[a0.4,64]<1>:ud 0x0:ud
(W) mov (16|M0) r[a0.4,128]<1>:ud 0x0:ud
(W) mov (16|M0) r[a0.4,192]<1>:ud 0x0:ud
(W) add (1|M0) a0.4<1>:uw a0.4<0;1,0>:uw 256:uw
(W) cmp (1|M0) (lt)f0.0 null<1>:uw a0.4<0;1,0>:uw 6144:uw {A@1}
(W&f0.0) jmpi LZero
(W) mov (1|M0) r9.3<1>:d 1:w {A@1}
(W) mov (1|M0) r9.0<1>:d 0:w {A@1}
(W) jmpi LChunk
// Gate and Q16, a head at a time: v = sum / mass / (1 + exp(-gate)). A block of 32 channels (a lane) shares one scale.
// a0.4, a0.5: the head's sums; a0.6: its reciprocal mass.
LFinish:
        sync.allwr null
        sync.nop null {A@1}
(W) math.inv (4|M0) r15.0<1>:f r15.0<1;1,0>:f {$0}
        sync.allwr null
(W) mov (1|M0) a0.4<1>:uw 2048:uw {A@1}
(W) mov (1|M0) a0.5<1>:uw 2560:uw
(W) mov (1|M0) a0.6<1>:uw 480:uw
(W) mov (1|M0) r9.5<1>:d 0:w
// Tile address of the first head: (m blocks + ((token / 8) blocks + 8 head) 128 + (token % 8) 8) words, blocks = 64 a key head.
(W) add (1|M0) r9.6<1>:d r8.2<0;1,0>:d r6.0<0;1,0>:d
(W) shl (1|M0) r9.7<1>:d r5.6<0;1,0>:d 6:w
(W) mul (1|M0) r9.0<1>:d r9.7<0;1,0>:d r5.14<0;1,0>:uw {I@1}
(W) shr (1|M0) r9.1<1>:ud r9.6<0;1,0>:ud 3:w
(W) mul (1|M0) r9.1<1>:d r9.1<0;1,0>:d r9.14<0;1,0>:uw {I@1}
(W) shl (1|M0) r9.2<1>:d r2.1<0;1,0>:d 1:w
(W) add (1|M0) r9.2<1>:d r9.2<0;1,0>:d r8.1<0;1,0>:d {I@1}
(W) shl (1|M0) r9.2<1>:d r9.2<0;1,0>:d 5:w {I@1}
(W) add (1|M0) r9.1<1>:d r9.1<0;1,0>:d r9.2<0;1,0>:d {I@1}
(W) shl (1|M0) r9.1<1>:d r9.1<0;1,0>:d 7:w {I@1}
(W) and (1|M0) r9.7<1>:d r9.6<0;1,0>:d 7:w
(W) shl (1|M0) r9.7<1>:d r9.7<0;1,0>:d 3:w {I@1}
(W) add3 (1|M0) r9.0<1>:d r9.0<0;0>:d r9.1<0;0>:d r9.7<0>:d {I@1}
(W) shl (1|M0) r9.0<1>:d r9.0<0;1,0>:d 2:w {I@1}
// Scale address of lane l: (block m + token) words, block = 8 head + l (r9.2).
(W) mov (8|M0) r252.0<1>:w 0x76543210:v
(W) mov (8|M0) r252.0<1>:d r252.0<1;1,0>:uw {I@1}
(W) shl (8|M0) r253.0<1>:d r252.0<1;1,0>:d 9:w {I@1}
(W) add (8|M0) r253.0<1>:d r253.0<1;1,0>:d r9.0<0;1,0>:d {I@1}
(W) add (8|M0) r252.0<1>:d r252.0<1;1,0>:d r9.2<0;1,0>:d
(W) mul (8|M0) r252.0<1>:d r252.0<1;1,0>:d r5.14<0;1,0>:uw {I@1}
(W) add (8|M0) r252.0<1>:d r252.0<1;1,0>:d r9.6<0;1,0>:d {I@1}
(W) shl (8|M0) r252.0<1>:d r252.0<1;1,0>:d 2:w {A@1}
LGate:
(W) mov (1|M0) a0.0<1>:ud r6.2<0;1,0>:ud {A@1}
(W) add (16|M0) r236.0<1>:d r244.0<1;1,0>:d r10.1<0;1,0>:d
(W) add (16|M0) r238.0<1>:d r246.0<1;1,0>:d r10.1<0;1,0>:d
(W) add (16|M0) r240.0<1>:d r248.0<1;1,0>:d r10.1<0;1,0>:d
(W) add (16|M0) r242.0<1>:d r250.0<1;1,0>:d r10.1<0;1,0>:d
(W) send.ugm (16|M0) r16 r236 null:0 a0.0 0x24803500 {ExBSO,A@1,$0}
(W) send.ugm (16|M0) r24 r238 null:0 a0.0 0x24803500 {ExBSO,A@1,$1}
(W) send.ugm (16|M0) r32 r240 null:0 a0.0 0x24803500 {ExBSO,A@1,$2}
(W) send.ugm (16|M0) r40 r242 null:0 a0.0 0x24803500 {ExBSO,A@1,$3}
(W) mov (1|M0) r13.0<1>:ud r[a0.6]<0;1,0>:ud {A@1}
(W) mul (16|M0) r196.0<1>:f r[a0.4,0]<1;1,0>:f r13.0<0;1,0>:f {A@1}
(W) mul (16|M0) r198.0<1>:f r[a0.4,64]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r200.0<1>:f r[a0.4,128]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r202.0<1>:f r[a0.4,192]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r204.0<1>:f r[a0.4,256]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r206.0<1>:f r[a0.4,320]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r208.0<1>:f r[a0.4,384]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r210.0<1>:f r[a0.4,448]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r212.0<1>:f r[a0.5,0]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r214.0<1>:f r[a0.5,64]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r216.0<1>:f r[a0.5,128]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r218.0<1>:f r[a0.5,192]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r220.0<1>:f r[a0.5,256]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r222.0<1>:f r[a0.5,320]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r224.0<1>:f r[a0.5,384]<1;1,0>:f r13.0<0;1,0>:f
(W) mul (16|M0) r226.0<1>:f r[a0.5,448]<1;1,0>:f r13.0<0;1,0>:f
        sync.allwr null
        sync.allrd null
// Gates: r16-r47, a quarter at a time through r228-r235. a0.8: the quarter's gates, a0.9: its values.
(W) mov (1|M0) a0.8<1>:uw 512:uw {A@1}
(W) mov (1|M0) a0.9<1>:uw 6272:uw
// The block's largest value gathers in r193-r194: from an odd register its halves lie in different bank pairs.
(W) mov (16|M0) r193.0<1>:ud 0x0:ud {A@1}
LQuarter:
(W) mul (16|M0) r228.0<1>:f r[a0.8,0]<1;1,0>:f 0xBFB8AA3B:f {A@1}
(W) mul (16|M0) r230.0<1>:f r[a0.8,64]<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r232.0<1>:f r[a0.8,128]<1;1,0>:f 0xBFB8AA3B:f
(W) mul (16|M0) r234.0<1>:f r[a0.8,192]<1;1,0>:f 0xBFB8AA3B:f
        sync.nop null {A@1}
(W) math.exp (8|M0) r228.0<1>:f r228.0<1;1,0>:f {$0}
(W) math.exp (8|M0) r229.0<1>:f r229.0<1;1,0>:f {$1}
(W) math.exp (8|M0) r230.0<1>:f r230.0<1;1,0>:f {$2}
(W) math.exp (8|M0) r231.0<1>:f r231.0<1;1,0>:f {$3}
(W) math.exp (8|M0) r232.0<1>:f r232.0<1;1,0>:f {$4}
(W) math.exp (8|M0) r233.0<1>:f r233.0<1;1,0>:f {$5}
(W) math.exp (8|M0) r234.0<1>:f r234.0<1;1,0>:f {$6}
(W) math.exp (8|M0) r235.0<1>:f r235.0<1;1,0>:f {$7}
        sync.allwr null
(W) add (16|M0) r228.0<1>:f r228.0<1;1,0>:f 1.0:f
(W) add (16|M0) r230.0<1>:f r230.0<1;1,0>:f 1.0:f
(W) add (16|M0) r232.0<1>:f r232.0<1;1,0>:f 1.0:f
(W) add (16|M0) r234.0<1>:f r234.0<1;1,0>:f 1.0:f
        sync.nop null {A@1}
(W) math.inv (8|M0) r228.0<1>:f r228.0<1;1,0>:f {$0}
(W) math.inv (8|M0) r229.0<1>:f r229.0<1;1,0>:f {$1}
(W) math.inv (8|M0) r230.0<1>:f r230.0<1;1,0>:f {$2}
(W) math.inv (8|M0) r231.0<1>:f r231.0<1;1,0>:f {$3}
(W) math.inv (8|M0) r232.0<1>:f r232.0<1;1,0>:f {$4}
(W) math.inv (8|M0) r233.0<1>:f r233.0<1;1,0>:f {$5}
(W) math.inv (8|M0) r234.0<1>:f r234.0<1;1,0>:f {$6}
(W) math.inv (8|M0) r235.0<1>:f r235.0<1;1,0>:f {$7}
        sync.allwr null
(W) mul (16|M0) r228.0<1>:f r[a0.9,0]<1;1,0>:f r228.0<1;1,0>:f {A@1}
(W) mul (16|M0) r230.0<1>:f r[a0.9,64]<1;1,0>:f r230.0<1;1,0>:f
(W) mul (16|M0) r232.0<1>:f r[a0.9,128]<1;1,0>:f r232.0<1;1,0>:f
(W) mul (16|M0) r234.0<1>:f r[a0.9,192]<1;1,0>:f r234.0<1;1,0>:f
(W) sel (16|M0) (ge)f0.0 r193.0<1>:f (abs)r228.0<1;1,0>:f r193.0<1;1,0>:f {F@4}
(W) sel (16|M0) (ge)f0.0 r193.0<1>:f (abs)r230.0<1;1,0>:f r193.0<1;1,0>:f {F@1}
(W) sel (16|M0) (ge)f0.0 r193.0<1>:f (abs)r232.0<1;1,0>:f r193.0<1;1,0>:f {F@1}
(W) sel (16|M0) (ge)f0.0 r193.0<1>:f (abs)r234.0<1;1,0>:f r193.0<1;1,0>:f {F@1}
(W) mov (16|M0) r[a0.9,0]<1>:ud r228.0<1;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.9,64]<1>:ud r230.0<1;1,0>:ud
(W) mov (16|M0) r[a0.9,128]<1>:ud r232.0<1;1,0>:ud
(W) mov (16|M0) r[a0.9,192]<1>:ud r234.0<1;1,0>:ud
(W) add (2|M0) a0.8<1>:uw a0.8<1;1,0>:uw 256:uw
(W) cmp (1|M0) (lt)f0.0 null<1>:uw a0.8<0;1,0>:uw 1536:uw {A@1}
(W&f0.0) jmpi LQuarter
// r192: a block's largest value; r194, r195: 32767 over it, or 0 for a block of zeros.
(W) sel (8|M0) (ge)f0.0 r192.0<1>:f r193.0<1;1,0>:f r194.0<1;1,0>:f {A@1}
        sync.nop null {A@1}
(W) math.inv (8|M0) r194.0<1>:f r192.0<1;1,0>:f {$0}
        sync.allwr null
(W) mul (8|M0) r194.0<1>:f r194.0<1;1,0>:f 32767.0:f {A@1}
(W) cmp (8|M0) (gt)f0.0 null<1>:f r192.0<1;1,0>:f 0x0:f
(W&~f0.0) mov (8|M0) r194.0<1>:ud 0x0:ud {F@1}
(W) mov (8|M0) r195.0<1>:ud r194.0<1;1,0>:ud {I@1}
(W) mul (8|M0) r192.0<1>:f r192.0<1;1,0>:f 0x38000100:f
(W) mov (1|M0) a0.0<1>:ud r6.7<0;1,0>:ud
(W) send.ugm (8|M0) null r252 r192:1 a0.0 0x22000504 {ExBSO,A@1,$0}
        sync.allrd ($0)
// Codes as integers, then the words of a quarter's two groups: r228-r235 the low bytes of groups 0-7, r236-r243 the high ones.
(W) mov (1|M0) a0.9<1>:uw 6272:uw {A@1}
(W) mov (1|M0) a0.10<1>:uw 7296:uw
(W) mov (1|M0) a0.11<1>:uw 7552:uw {A@1}
LPack:
(W) mul (16|M0) r16.0<1>:f r[a0.9,0]<1;1,0>:f r194.0<1;1,0>:f {A@1}
(W) mul (16|M0) r18.0<1>:f r[a0.9,64]<1;1,0>:f r194.0<1;1,0>:f
(W) mul (16|M0) r20.0<1>:f r[a0.9,128]<1;1,0>:f r194.0<1;1,0>:f
(W) mul (16|M0) r22.0<1>:f r[a0.9,192]<1;1,0>:f r194.0<1;1,0>:f
(W) rnde (16|M0) r16.0<1>:f r16.0<1;1,0>:f {F@4}
(W) rnde (16|M0) r18.0<1>:f r18.0<1;1,0>:f {F@4}
(W) rnde (16|M0) r20.0<1>:f r20.0<1;1,0>:f {F@4}
(W) rnde (16|M0) r22.0<1>:f r22.0<1;1,0>:f {F@4}
(W) mov (16|M0) r16.0<1>:d r16.0<1;1,0>:f {F@4}
(W) mov (16|M0) r18.0<1>:d r18.0<1;1,0>:f {F@3}
(W) mov (16|M0) r20.0<1>:d r20.0<1;1,0>:f {F@2}
(W) mov (16|M0) r22.0<1>:d r22.0<1;1,0>:f {F@1}
(W) shl (16|M0) r24.0<1>:ud r18.0<1;1,0>:ud 8:w {A@1}
(W) shl (16|M0) r26.0<1>:ud r22.0<1;1,0>:ud 8:w
(W) shr (16|M0) r28.0<1>:ud r16.0<1;1,0>:ud 8:w
(W) shr (16|M0) r30.0<1>:ud r20.0<1;1,0>:ud 8:w
(W) bfn.0xCA (16|M0) r24.0<1>:ud r24.0<1;0>:ud r16.0<1;0>:ud 0xFF:uw {I@4}
(W) bfn.0xCA (16|M0) r26.0<1>:ud r26.0<1;0>:ud r20.0<1;0>:ud 0xFF:uw {I@4}
(W) bfn.0xCA (16|M0) r28.0<1>:ud r18.0<1;0>:ud r28.0<1;0>:ud 0xFF:uw {I@4}
(W) bfn.0xCA (16|M0) r30.0<1>:ud r22.0<1;0>:ud r30.0<1;0>:ud 0xFF:uw {I@4}
(W) mov (16|M0) r24.1<2>:uw r26.0<2;1,0>:uw {I@3}
(W) mov (16|M0) r28.1<2>:uw r30.0<2;1,0>:uw {I@2}
(W) mov (16|M0) r[a0.10]<1>:ud r24.0<1;1,0>:ud {A@1}
(W) mov (16|M0) r[a0.11]<1>:ud r28.0<1;1,0>:ud {A@1}
(W) add (1|M0) a0.9<1>:uw a0.9<0;1,0>:uw 256:uw
(W) add (1|M0) a0.10<1>:uw a0.10<0;1,0>:uw 64:uw {I@1}
(W) add (1|M0) a0.11<1>:uw a0.11<0;1,0>:uw 64:uw {I@1}
(W) cmp (1|M0) (lt)f0.0 null<1>:uw a0.10<0;1,0>:uw 7552:uw {A@1}
(W&f0.0) jmpi LPack
(W) add (8|M0) r16.0<1>:d r253.0<1;1,0>:d 16:w {A@1}
(W) add (8|M0) r17.0<1>:d r253.0<1;1,0>:d 256:w
(W) add (8|M0) r18.0<1>:d r253.0<1;1,0>:d 272:w
(W) send.ugm (8|M0) null r253 r236:4 a0.0 0x22003504 {ExBSO,A@1,$1}
(W) send.ugm (8|M0) null r16 r240:4 a0.0 0x22003504 {ExBSO,A@1,$2}
(W) send.ugm (8|M0) null r17 r228:4 a0.0 0x22003504 {ExBSO,A@1,$3}
(W) send.ugm (8|M0) null r18 r232:4 a0.0 0x22003504 {ExBSO,A@1,$4}
        sync.allrd null
// The next head: its sums, mass and gates, eight blocks on.
(W) add (2|M0) a0.4<1>:uw a0.4<1;1,0>:uw 1024:uw {A@1}
(W) add (1|M0) a0.6<1>:uw a0.6<0;1,0>:uw 4:uw {I@1}
(W) add (1|M0) r10.1<1>:d r10.1<0;1,0>:d 2048:w
(W) add (8|M0) r253.0<1>:d r253.0<1;1,0>:d 4096:w
(W) shl (1|M0) r9.7<1>:d r5.7<0;1,0>:d 5:w
(W) add (8|M0) r252.0<1>:d r252.0<1;1,0>:d r9.7<0;1,0>:d {I@1}
(W) add (1|M0) r9.5<1>:d r9.5<0;1,0>:d 1:w
(W) cmp (1|M0) (lt)f0.0 null<1>:d r9.5<0;1,0>:d 4:w {A@1}
(W&f0.0) jmpi LGate
(W) mov (8|M0) r255.0<1>:ud r2.0<1;1,0>:ud {A@1}
(W) send.gtwy (1|M0) null r255 null:0 0x0 0x02000010 {EOT,A@1}
L864:
(W)     mov (16|M0)              null<1>:ud    0xA31D2CBA:ud                             
(W)     mov (16|M0)              null<1>:ud    0xEDF4CCA4:ud                             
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
