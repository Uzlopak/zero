// attn_qsa_nvfp4: attn_g8_nvfp4 over a selected set of positions (source of truth; bootstrapped from ../attn_qsa_nvfp4.cl,
// generated from attn_nvfp4_body.clh with CELLS defined; see src/qwen4_kv_nvfp4.hpp and qsa_select). The instruction
// stream is attn_g8_nvfp4's except where noted: the token's positions come from a row of `cells` instead of 0..position,
// staged per chunk through SLM. Group x = KV head kv, y = segment (a run of 64-position chunks, joined later by
// attn_merge), z = token; 128 work-items = 16 subgroups of 8 (SIMD8). Keys and values are rows of 144 bytes per
// (position, kv head): 128 bytes of E2M1 codes (byte b: value 2b in the low nibble, 2b + 1 in the high one) then 16 E4M3
// scale bytes, one per 16 values of the 256. cells[token * width] = {count, positions (ascending)}; with the list
// 0..position the partials equal attn_g8_nvfp4's bit for bit. Output: partials[((kv * 8 + h) * runs + segment) * 258]:
// 256 unnormalised sums, the segment's peak score, its total (online softmax: sums and total are relative to the peak).
// Stateless 64-bit addressing (a64): the pointers are lo/hi register pairs.
// SLM: query [8 heads][64 float4] at 0x0 (transposed, float4 8L + j of a head at j * 8 + L, so the 8 lanes of a subgroup
// read 128 contiguous bytes), coeff [64][8] floats at 0x2000 (index key * 8 + head; first the scaled scores, then the
// softmax weights), peak[8] at 0x2800, total[8] at 0x2820, keep[8] at 0x2840, cell[64] at 0x2860.
// Registers: arguments q4 r4.0-1, partials r4.2-3, keys r4.4-5, values r4.6-7, cells r5.0-1, width r5.2, kv_heads r5.3,
// runs r5.5 (get_num_groups(1)). r78 thread payload (group x r78.1 = kv, y r78.6 = segment, z r78.7 = token; subgroup id
// r78.8:ub); segment r79.0, token r79.1, kv r79.2; lane r4.0:uw (also r103), tid r84; q4 pointer r18.0 / r79.7, partials
// pointer r80.0 / r79.3, cells row pointer r81.0 / r79.5, key_rows r82.0 / r79.6, stride (kv_heads * 144) r80.1; count
// (cells[0]) r85.0, chunks r18.1, begin then the chunk r83.0, end r79.4; the chunk loop's from (chunk * 64) r5.0, here r4.6;
// the key loop's i r80.2. acc[h] (float2 per work-item: channels 2 * tid, 2 * tid + 1) in r88-r102 pairs, as in
// attn_g8_nvfp4.
// Prologue: dispatch delivers the arguments in r1 (kept in r4) and r5, then the payload reads.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x20:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Keep argument bytes 0-31 in r4.
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
// send: per-thread payload (local ids) into r1-r2.
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
// send: per-thread payload into r3.
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
// send: argument bytes 32-63 (cells, width, kv_heads, runs) into r5.
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x021842FD           {A@1,$2} // wr:1h+0, rd:1; oword aligned block read x2
(W)     mov (8|M0)               r78.0<1>:ud   r0.0<1;1,0>:ud                  
// cr0 float-mode bits as the compiler sets them.
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
// segment, token and kv from the thread payload; runs == 0 (f1.0) would mean an empty grid.
(W)     mov (2|M0)               r79.0<1>:d    r78.6<1;1,0>:d                   {A@1}
(W)     cmp (8|M0)    (eq)f1.0   null<1>:d     r5.5<0;1,0>:d     0:w               {$2.dst}
// Pointers: q4 += token * kv_heads * 8192 bytes (r18.0 / r79.7); partials += token * kv_heads * 8 * runs * 1032 bytes (r80.0 /
// r79.3; 258 floats a (head, run)); cells += token * width * 4 (r81.0 / r79.5); key_rows = keys + kv * 144 and
// value_rows = values + kv * 144 follow the division below.
(W)     mul (1|M0)               acc0.0<1>:ud  r79.1<0;1,0>:ud   r5.6<0;1,0>:uw   {I@2}
(W)     mach (1|M0)              r3.0<1>:ud    r79.1<0;1,0>:ud   r5.3<0;1,0>:ud   {AccWrEn,$1.dst}
(W)     mov (1|M0)               r79.2<1>:d    r78.1<0;1,0>:d                  
(W)     mov (1|M0)               r2.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$0.dst}
(W)     shl (1|M0)               r9.2<1>:d     r3.0<0;1,0>:d     3:w               {Compacted,I@3}
(W)     shl (1|M0)               r5.7<1>:d     r2.0<0;1,0>:d     13:w               {Compacted,I@2}
(W)     shl (1|M0)               r9.0<1>:d     r2.0<0;1,0>:d     3:w               {Compacted}
(W)     addc (1|M0)              r18.0<1>:ud   r5.7<0;1,0>:ud    r4.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     shr (1|M0)               r9.1<1>:ud    r2.0<0;1,0>:ud    29:w              
(W)     mov (1|M0)               r8.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:ud  r9.0<0;1,0>:ud    r5.10<0;1,0>:uw  {I@4}
(W)     mach (1|M0)              r12.0<1>:ud   r9.0<0;1,0>:ud    r5.5<0;1,0>:ud   {AccWrEn}
(W)     shl (1|M0)               r6.1<1>:d     r3.0<0;1,0>:d     13:w               {Compacted}
(W)     shr (1|M0)               r6.0<1>:ud    r2.0<0;1,0>:ud    19:w              
(W)     or (1|M0)                r10.0<1>:d    r9.2<0;1,0>:d     r9.1<0;1,0>:d    {I@6}
(W)     mov (1|M0)               r11.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r6.1<0;1,0>:d     r6.0<0;1,0>:d    {Compacted,I@3}
(W)     mul (1|M0)               acc0.0<1>:d   r5.5<0;1,0>:ud    r10.0<0;1,0>:uw  {I@3}
(W)     mach (1|M0)              r6.0<1>:d     r5.5<0;1,0>:ud    r10.0<0;1,0>:d  
(W)     mul (1|M0)               acc0.0<1>:ud  r11.0<0;1,0>:ud   0x408:uw              {I@4}
(W)     add3 (1|M0)              r79.7<1>:ud   r8.0<0;0>:ud      r7.0<0;0>:ud      r4.1<0>:ud       {I@4}
(W)     mach (1|M0)              r8.0<1>:ud    r11.0<0;1,0>:ud   0x408:ud              {AccWrEn}
(W)     add (1|M0)               r5.7<1>:d     r12.0<0;1,0>:d    r6.0<0;1,0>:d    {Compacted,I@4}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               r13.0<1>:d    r5.7<0;1,0>:d     0x408:uw              {I@2}
(W)     addc (1|M0)              r80.0<1>:ud   r7.0<0;1,0>:ud    r4.2<0;1,0>:ud   {AccWrEn,I@2}
(W)     add (1|M0)               r2.0<1>:d     r8.0<0;1,0>:d     r13.0<0;1,0>:d   {Compacted,I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r79.1<0;1,0>:d    r5.4<0;1,0>:uw  
(W)     mach (1|M0)              r9.0<1>:d     r79.1<0;1,0>:d    r5.2<0;1,0>:d   
(W)     add3 (1|M0)              r79.3<1>:ud   r3.0<0;0>:ud      r2.0<0;0>:ud      r4.3<0>:ud       {I@3}
(W)     shl (1|M0)               r9.1<1>:d     r9.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     shr (1|M0)               r6.0<1>:ud    r9.0<0;1,0>:ud    30:w              
(W)     addc (1|M0)              r81.0<1>:ud   r9.1<0;1,0>:ud    r5.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r81.0<0;1,0>:f                   {Compacted,I@2}
(W)     add3 (1|M0)              r79.5<1>:ud   r10.0<0;0>:ud     r6.0<0;0>:ud      r5.1<0>:ud       {I@1}
(W)     mov (1|M0)               r12.1<2>:d    r79.5<0;1,0>:d                   {I@1}
// send: load count = cells[token * width] (the row's first dword) into r85.
(W)     send.ugm (1|M0)          r85      r12     null:0  0x0            0x02108580           {A@1,$3} // wr:1+0, rd:1; load.ugm.d32x1t.a64
// chunks = (count + 63) / 64 (r18.1); per = (chunks + runs - 1) / runs through the compiler's float reciprocal and
// correction (no 64-bit emulation), lines 69-99.
(W)     add (1|M0)               r5.7<1>:d     r85.0<0;1,0>:d    63:w               {Compacted,$3.dst}
(W)     shr (1|M0)               r18.1<1>:ud   r5.7<0;1,0>:ud    6:w               {I@1}
(~f1.0) goto (8|M0)                          L896                  L896                
L864:
(W)     mov (1|M0)               r79.4<1>:d    -1:w                              
        goto (8|M0)                          L896                  L1328                
L896:
        join (8|M0)                          L1328                                
L912:
(W)     add (1|M0)               r2.0<1>:d     r18.1<0;1,0>:d    r5.5<0;1,0>:d    {I@5}
(W)     add3 (1|M0)              r2.1<1>:d     r18.1<0;0>:d      r5.5<0;0>:d       -1:w              
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r5.7<1>:f     r5.5<0;1,0>:ud                   {A@1}
(W)     mov (1|M0)               r3.3<1>:f     0xB4C00000:f                               {Compacted}
(W)     math.inv (1|M0)          r8.0<1>:f     r5.7<0;1,0>:f                    {@2,$4}
(W)     mov (1|M0)               r3.2<1>:f     r2.1<0;1,0>:ud                   {I@2}
        sync.nop                             null                             {Compacted,$4.dst}
(W)     mad (1|M0)               r6.0<1>:f     r8.0<0;0>:f       r3.3<0;0>:f       r8.0<0>:f        {Compacted,F@2}
(W)     mov (1|M0)               r2.2<1>:ud    r5.7<0;1,0>:f                   
(W)     mov (1|M0)               r9.0<1>:ud    r3.2<0;1,0>:f                    {F@2}
(W)     mul (1|M0)               r6.1<1>:f     r3.2<0;1,0>:f     r6.0<0;1,0>:f    {F@1}
(W)     add (1|M0)               r3.0<1>:d     r5.5<0;1,0>:d     -r2.2<0;1,0>:d   {I@2}
(W)     add3 (1|M0)              r3.1<1>:d     r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@2}
(W)     mov (1|M0)               r7.0<1>:ud    r6.1<0;1,0>:f                    {F@1}
(W)     mov (1|M0)               r12.0<1>:f    r3.0<0;1,0>:ud                   {Compacted,I@3}
(W)     mov (1|M0)               r12.1<1>:f    r3.1<0;1,0>:ud                   {Compacted,I@2}
(W)     mov (1|M0)               r7.1<1>:f     r7.0<0;1,0>:ud                   {Compacted,I@1}
(W)     mad (1|M0)               r7.2<1>:f     r3.2<0;0>:f       r7.1<0;0>:f       -r5.7<0>:f       {F@1}
(W)     mad (1|M0)               r2.1<1>:f     r12.1<0;0>:f      r7.1<0;0>:f       -r12.0<0>:f     
(W)     add (1|M0)               r10.0<1>:f    r7.2<0;1,0>:f     r2.1<0;1,0>:f    {F@1}
(W)     mul (1|M0)               r11.0<1>:f    r6.0<0;1,0>:f     r10.0<0;1,0>:f   {Compacted,F@1}
(W)     xor (1|M0)               cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x30:uw              {A@1}
(W)     mov (1|M0)               r8.0<1>:ud    r11.0<0;1,0>:f                   {A@1}
(W)     add (1|M0)               r8.1<1>:d     r8.0<0;1,0>:d     r7.0<0;1,0>:d    {Compacted,I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r8.1<0;1,0>:d     r5.10<0;1,0>:uw  {I@1}
(W)     mach (1|M0)              r9.0<1>:d     r8.1<0;1,0>:d     r5.5<0;1,0>:d   
(W)     add3 (1|M0)              r13.0<1>:d    r2.0<0;0>:d       -r9.0<0;0>:d      -1:w               {I@1}
(W)     cmp (1|M0)    (ge)f1.0   r16.0<1>:ud   r13.0<0;1,0>:ud   r5.5<0;1,0>:ud   {I@1}
(W)     add3 (1|M0)              r79.4<1>:d    r8.0<0;0>:d       r7.0<0;0>:d       -r16.0<0>:d      {I@1}
// begin = segment * per; end = min(chunks, begin + per) (r79.4); key_rows and value_rows set up.
L1328:
        join (8|M0)                          L1344                                
L1344:
(W)     mul (1|M0)               acc0.0<1>:d   r79.0<0;1,0>:d    r79.8<0;1,0>:uw  {Compacted,I@2}
(W)     mach (1|M0)              r83.0<1>:d    r79.0<0;1,0>:d    r79.4<0;1,0>:d   {Compacted}
(W)     mul (1|M0)               r3.0<1>:d     r79.2<0;1,0>:d    144:w               {Compacted}
(W)     add (1|M0)               r2.0<1>:d     r83.0<0;1,0>:d    r79.4<0;1,0>:d   {Compacted,I@2}
(W)     addc (1|M0)              r82.0<1>:ud   r4.4<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     sel (1|M0)    (lt)f0.0   r79.4<1>:ud   r18.1<0;1,0>:ud   r2.0<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r6.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r86.0<1>:ud   r4.6<0;1,0>:ud    r3.0<0;1,0>:ud   {AccWrEn}
// begin >= end: this run has no keys.
(W)     cmp (8|M0)    (lt)f0.1   null<1>:ud    r83.0<0;1,0>:ud   r79.4<0;1,0>:ud  {I@3}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        mov (8|M0)               r84.0<1>:d    r1.0<1;1,0>:uw                  
(W)     add (1|M0)               r79.6<1>:ud   r6.0<0;1,0>:ud    r4.5<0;1,0>:ud   {I@5}
(W)     add (1|M0)               r4.4<1>:ud    r7.0<0;1,0>:ud    r4.7<0;1,0>:ud   {I@3}
(f0.1)  goto (8|M0)                          L1776                  L1776                
L1520:
// Work-items 0..7 only: store the empty run's partials, peak = -inf, total = 0 (partials[... + 256 .. 257]); the sums are
// not written (attn_merge reads none of them).
        cmp (8|M0)    (lt)f0.0   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.0) goto (8|M0)                          L1776                  L22176                
L1552:
(W)     shl (1|M0)               r2.0<1>:d     r79.2<0;1,0>:d    3:w               {Compacted}
(W)     mov (1|M0)               r3.0<1>:d     256:w                              
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r84.0<1;1,0>:d   {Compacted,I@2}
        mov (8|M0)               r14.0<1>:f    -inf:f                               {Compacted}
(W)     mul (8|M0)               acc0.0<1>:d   r8.0<1;1,0>:d     r5.10<0;1,0>:uw  {Compacted,I@1}
        mach (8|M0)              r8.0<1>:d     r8.0<1;1,0>:d     r5.5<0;1,0>:d    {Compacted}
        mov (8|M0)               r15.0<1>:d    0:w                              
        add (8|M0)               r8.0<1>:d     r8.0<1;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@2}
        mad (8|M0)               r9.0<1>:d     r3.0<0;0>:w       r8.0<1;0>:d       258:w               {I@1}
        shl (8|M0)               r6.0<1>:d     r9.0<1;1,0>:d     2:w               {Compacted,I@1}
        shr (8|M0)               r9.0<1>:ud    r9.0<1;1,0>:ud    30:w              
        addc (8|M0)              r7.0<1>:ud    r80.0<0;1,0>:ud   r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r11.0<1>:ud   acc0.0<1;0>:ud    r79.3<0;0>:ud     r9.0<1>:ud       {I@3}
        mov (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r12.0<2>:d    r7.0<1;1,0>:d                   
// send: store peak and total (d32x2) for head tid.
        send.ugm (8|M0)          null     r12     r14:2   0x0            0x04001584           {A@1,$5} // wr:2+2, rd:0; store.ugm.d32x2.a64
        goto (8|M0)                          L1776                  L22176                
L1776:
        join (8|M0)                          L22176                                
L1792:
// Stage the query: tid < 512 (4 iterations of i = tid, tid + 128, ...): SLM[((i / 64) * 64 + (i % 8) * 8 + (i % 64) / 8) * 16] =
// q4[kv * 512 + i] (a float4).
        cmp (8|M0)    (lt)f1.1   null<1>:uw    r1.0<1;1,0>:uw    0x200:uw             
(W)     mov (8|M0)               r4.0<1>:w     0x76543210:v                              
(~f1.1) goto (8|M0)                          L2400                  L2400                
L1840:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     3:w              
        shr (8|M0)               r3.0<1>:ud    r84.0<1;1,0>:ud   3:w              
        and (8|M0)               r2.0<1>:w     r2.0<1;1,0>:w     56:w               {I@2}
        mov (8|M0)               r118.0<1>:f   r84.0<1;1,0>:f                   {Compacted}
        and (8|M0)               r122.0<1>:d   r3.0<1;1,0>:d     7:w               {Compacted,I@2}
        mov (8|M0)               r124.0<1>:d   r2.0<1;1,0>:uw                   {I@2}
L1920:
(W)     shl (1|M0)               r2.0<1>:d     r79.2<0;1,0>:d    9:w               {Compacted}
        and (8|M0)               r16.0<1>:d    r118.0<1;1,0>:d   448:w               {Compacted,F@1}
        or (8|M0)                r8.0<1>:d     r2.0<0;1,0>:d     r118.0<1;1,0>:d  {Compacted,I@2}
        cmp (8|M0)    (lt)f1.0   null<1>:ud    r118.0<1;1,0>:ud  0x180:uw             
        shl (8|M0)               r3.0<1>:d     r8.0<1;1,0>:d     4:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    28:w              
        addc (8|M0)              r6.0<1>:ud    r18.0<0;1,0>:ud   r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        bfn.0xFE (8|M0)          r17.0<1>:ud   r16.0<1;0>:ud     r124.0<1;0>:ud    r122.0<1>:ud     {$6.src} // s0|s1|s2
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        shl (8|M0)               r17.0<1>:d    r17.0<1;1,0>:d    4:w               {Compacted,I@2}
        add3 (8|M0)              r9.0<1>:ud    acc0.0<1;0>:ud    r79.7<0;0>:ud     r8.0<1>:ud      
        mov (8|M0)               r10.1<2>:ud   r9.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r6.0<1;1,0>:d                   
// send: load q4[kv * 512 + i] (a float4 per work-item).
        send.ugm (8|M0)          r12      r10     null:0  0x0            0x04403580           {A@1,$7} // wr:2+0, rd:4; load.ugm.d32x4.a64
        sync.nop                             null                             {Compacted,$7.dst}
// send: SLM store of the float4 at the transposed index.
        send.slm (8|M0)          null     r17     r12:4   0x0            0x02003504           {$6} // wr:1+4, rd:0; store.slm.d32x4.a32
// Loop until i + 128 >= 512.
(~f1.0) goto (8|M0)                          L2160                  L2160                
L2136:
        add (8|M0)               r118.0<1>:d   r118.0<1;1,0>:d   128:w               {Compacted}
(W)     jmpi                                 L1920                                
L2160:
        join (8|M0)                          L2400                                
// Work-items 0..7: peak[tid] = -inf (0x2800), total[tid] = 0 (0x2820), keep[tid] = 1.0 (0x2840).
L2176:
        cmp (8|M0)    (lt)f0.1   null<1>:uw    r1.0<1;1,0>:uw    0x8:uw             
(~f0.1) goto (8|M0)                          L2400                  L2400                
L2208:
        shl (8|M0)               r2.0<1>:w     r1.0<1;1,0>:w     2:w              
        mov (8|M0)               r7.0<1>:f     -inf:f                               {Compacted}
        or (8|M0)                r3.0<1>:w     r2.0<1;1,0>:w     10240:w               {I@1}
        or (8|M0)                r8.0<1>:w     r2.0<1;1,0>:w     10272:w              
        or (8|M0)                r2.0<1>:w     r2.0<1;1,0>:w     10304:w              
        mov (8|M0)               r10.0<1>:f    0.0:f                               {Compacted}
        sync.nop                             null                             {Compacted,$6.src}
        mov (8|M0)               r12.0<1>:f    1.0:f                               {Compacted,$5.src}
        mov (8|M0)               r6.0<1>:ud    r3.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r9.0<1>:ud    r8.0<1;1,0>:uw                   {I@3}
        mov (8|M0)               r11.0<1>:ud   r2.0<1;1,0>:uw                   {I@3}
// send: SLM store peak[tid] = -inf.
        send.slm (8|M0)          null     r6      r7:1    0x0            0x02000504           {A@3,$8} // wr:1+1, rd:0; store.slm.d32.a32
// send: SLM store total[tid] = 0.
        send.slm (8|M0)          null     r9      r10:1   0x0            0x02000504           {A@2,$9} // wr:1+1, rd:0; store.slm.d32.a32
// send: SLM store keep[tid] = 1.0.
        send.slm (8|M0)          null     r11     r12:1   0x0            0x02000504           {A@1,$10} // wr:1+1, rd:0; store.slm.d32.a32
L2400:
        join (8|M0)                          L22176                                
L2416:
// SLM fence and workgroup barrier (the staged query, peak, total and keep are visible).
(W)     mov (1|M0)               r79.28<2>:b   r78.8<0;1,0>:b                  
(W)     mul (1|M0)               r80.1<1>:d    r5.3<0;1,0>:d     144:w              
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$11} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                             
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$11.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$12} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// acc[h] = 0 for the 8 heads (16 registers).
(W)     mov (1|M0)               r4.7<1>:d     r79.28<0;1,0>:ub                
        mov (8|M0)               r103.0<1>:d   r4.0<1;1,0>:uw                  
        mov (8|M0)               r102.0<1>:ud  0x0:ud                             
        mov (8|M0)               r101.0<1>:ud  0x0:ud                             
        mov (8|M0)               r100.0<1>:ud  0x0:ud                             
        mov (8|M0)               r99.0<1>:ud   0x0:ud                             
        mov (8|M0)               r98.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r97.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r96.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r95.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r94.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r93.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r92.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r91.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r90.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r89.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r88.0<1>:f    0.0:f                               {Compacted}
        mov (8|M0)               r87.0<1>:f    0.0:f                               {Compacted}
// Chunk loop, chunk = begin .. end - 1 (uniform; the back edge is at 1448).
L2736:
// from = chunk * 64 (r5.0); here = min(64, count - from) (r4.6).
(W)     shl (1|M0)               r5.0<1>:d     r83.0<0;1,0>:d    6:w               {Compacted}
(W)     add (1|M0)               r80.3<1>:d    r85.0<0;1,0>:d    -r5.0<0;1,0>:d   {Compacted,I@1}
(W)     sel (1|M0)    (lt)f0.0   r4.6<1>:ud    r80.3<0;1,0>:ud   0x40:uw              {I@1}
// Work-items tid < here stage the chunk's positions: cell[tid] = cells[1 + from + tid] (SLM 0x2860 + tid * 4).
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r4.6<0;1,0>:ud    r84.0<1;1,0>:ud  {I@1}
(~f0.0) goto (8|M0)                          L3016                  L3016                
L2800:
        add3 (8|M0)              r8.0<1>:d     r5.0<0;0>:d       r84.0<1;0>:d      1:w              
        sync.allrd                           ($6,$10)                
        shl (8|M0)               r12.0<1>:d    r84.0<1;1,0>:d    2:w               {Compacted,$5.src}
        shl (8|M0)               r2.0<1>:d     r8.0<1;1,0>:d     2:w               {Compacted,I@2}
        shr (8|M0)               r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        sync.allrd                           ($12,$13)                
        addc (8|M0)              r3.0<1>:ud    r81.0<0;1,0>:ud   r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    10336:w              
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$8.src}
        add3 (8|M0)              r7.0<1>:ud    acc0.0<1;0>:ud    r79.5<0;0>:ud     r8.0<1>:ud       {I@4}
        sync.nop                             null                             {Compacted,$9.src}
        mov (8|M0)               r10.1<2>:ud   r7.0<1;1,0>:ud                   {I@1}
        mov (8|M0)               r10.0<2>:d    r3.0<1;1,0>:d                   
// send: load cells[1 + from + tid] (a64).
        send.ugm (8|M0)          r9       r10     null:0  0x0            0x04100580           {A@1,$14} // wr:2+0, rd:1; load.ugm.d32.a64
// send: SLM store cell[tid].
        send.slm (8|M0)          null     r12     r9:1    0x0            0x02000504           {$14} // wr:1+1, rd:0; store.slm.d32.a32
L3016:
        join (8|M0)                          L18368                                
L3032:
// SLM fence and barrier: cell[] is complete for the scores and the values below.
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$13.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$12.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$0} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// here > subgroup: this subgroup has at least one key.
(W)     cmp (8|M0)    (gt)f0.1   null<1>:ud    r4.6<0;1,0>:ud    r4.7<0;1,0>:ud  
(W)     mov (1|M0)               r4.5<1>:f     -0.0:f                               {Compacted}
(~f0.1) goto (8|M0)                          L15696                  L15696                
L3168:
(W)     mov (1|M0)               r80.2<1>:d    r4.7<0;1,0>:d                   
// Key loop: i = subgroup, subgroup + 16, ... while i < here; a subgroup scores key cell[i] against all 8 heads. Row =
// key_rows + cell[i] * stride (the 64-bit product); lane L loads code bytes 16L..16L+15 and scale bytes 2L, 2L + 1.
L3184:
        sync.nop                             null                             {Compacted,$1.src}
(W)     shl (1|M0)               r2.0<1>:d     r80.2<0;1,0>:d    2:w               {Compacted,I@1}
        shl (8|M0)               r10.0<1>:w    r4.0<1;1,0>:w     4:w               {$9.src}
        sync.nop                             null                             {Compacted,$0.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
        sync.nop                             null                             {Compacted,$10.src}
        mov (8|M0)               r11.0<1>:d    r10.0<1;1,0>:uw                  {I@2}
        sync.nop                             null                             {Compacted,$8.src}
// send: SLM load cell[i] (0x2860 + i * 4, one lane).
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
        mov (8|M0)               r20.0<1>:d    r4.0<1;1,0>:uw                  
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r80.2<0;1,0>:uw  {Compacted,$2.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r80.1<0;1,0>:d   {Compacted}
        shl (8|M0)               r6.0<1>:d     r20.0<1;1,0>:d    1:w               {Compacted,I@3}
(W)     addc (1|M0)              r8.0<1>:ud    r82.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@2}
        shr (8|M0)               r20.0<1>:ud   r20.0<1;1,0>:ud   31:w              
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$14.src}
        sync.allrd                           ($5,$6)                
        addc (8|M0)              r12.0<1>:ud   r8.0<0;1,0>:ud    r11.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r5.7<1>:ud    r9.0<0;1,0>:ud    r79.6<0;1,0>:ud  {I@2}
        mov (8|M0)               r13.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r2.0<1>:ud    r8.0<0;1,0>:ud    0x80:ud              {AccWrEn}
        add (8|M0)               r14.1<2>:ud   r13.0<1;1,0>:ud   r5.7<0;1,0>:ud   {I@2}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r7.0<1>:ud    r2.0<0;1,0>:ud    r6.0<1;1,0>:ud   {AccWrEn,Compacted,I@3}
(W)     add (1|M0)               r2.1<1>:ud    r3.0<0;1,0>:ud    r5.7<0;1,0>:ud   {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        mov (8|M0)               r14.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M0)              r10.0<1>:ud   acc0.0<1;0>:ud    r2.1<0;0>:ud      r20.0<1>:ud      {I@3}
// send: load the lane's 16 code bytes (d32x4, four dwords: groups 2L and 2L + 1).
        send.ugm (8|M0)          r16      r14     null:0  0x0            0x04403580           {A@2,$3} // wr:2+0, rd:4; load.ugm.d32x4.a64
        mov (8|M0)               r22.1<2>:ud   r10.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r22.0<2>:d    r7.0<1;1,0>:d                   
// send: load the lane's two scale bytes at row + 128 + 2L (d16u32).
        send.ugm (8|M0)          r11      r22     null:0  0x0            0x04100B80           {A@1,$4} // wr:2+0, rd:1; load.ugm.d16u32.a64
// Decode: scale bytes low = scales & 255 and high = scales >> 8 through e4m3 (selects: byte < 8 subnormal byte * 2^-9, else
// (byte << 20) + 0x3C000000 as a float; byte 127 is NaN); then, per nibble, e2m1 as float bits (sign from bit 3, magnitude
// bits for m = 1..7, m = 0 masked to 0), times the scale: key[0..7], float4 each, from the dwords s0..s3 (key[0..3] use
// `low`, key[4..7] `high`). Interleaved with the query loads and dot products below.
        shl (8|M0)               r15.0<1>:d    r16.0<1;1,0>:d    28:w               {Compacted,$3.dst}
        shl (8|M0)               r26.0<1>:d    r17.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r34.0<1>:d    r18.0<1;1,0>:d    28:w               {Compacted}
        shr (8|M0)               r6.0<1>:ud    r11.0<2;1,0>:uw   8:w               {$4.dst}
        cmp (8|M0)    (gt)f0.1   null<1>:uw    r11.0<2;1,0>:uw   0x7FF:uw             
        shl (8|M0)               r9.0<1>:d     r6.0<1;1,0>:d     20:w               {Compacted,I@2}
        and (8|M0)               r8.0<1>:d     r11.0<2;1,0>:uw   255:w              
        mov (8|M0)               r7.0<1>:f     r6.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f0.0   null<1>:d     r6.0<1;1,0>:d     127:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1006632960:d               {I@3}
        shl (8|M0)               r12.0<1>:d    r8.0<1;1,0>:d     20:w               {Compacted,I@3}
        cmp (8|M0)    (gt)f1.1   null<1>:ud    r8.0<1;1,0>:ud    0x7:uw             
        mul (8|M0)               r7.0<1>:f     r7.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
(f0.1)  mov (8|M0)               r7.0<1>:f     r9.0<1;1,0>:f                    {I@3}
        mov (8|M0)               r3.0<1>:f     r8.0<1;1,0>:ud                   {Compacted}
        cmp (8|M0)    (eq)f1.0   null<1>:d     r8.0<1;1,0>:d     127:w              
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1006632960:d               {I@3}
(~f0.0) sel (8|M0)               acc0.0<1>:f   r7.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@2}
        and (8|M0)    (eq)f0.0   r14.0<1>:d    r16.0<1;1,0>:d    7:w               {Compacted,F@1}
        mul (8|M0)               r3.0<1>:f     r3.0<1;1,0>:f     1.953125e-03:f               {Compacted}
(f1.1)  mov (8|M0)               r3.0<1>:f     r12.0<1;1,0>:f                   {I@2}
        shr (8|M0)               r11.0<1>:ud   r16.0<1;1,0>:ud   4:w              
(~f1.0) sel (8|M0)               acc1.0<1>:f   r3.0<1;1,0>:f     qnan(0x3FFFFF):f               {F@1}
        cmp (8|M0)    (gt)f1.0   r8.0<1>:ud    r14.0<1;1,0>:ud   0x1:uw              {A@1}
        and (8|M0)    (eq)f1.1   r22.0<1>:d    r11.0<1;1,0>:d    7:w               {I@2}
        shr (8|M0)               r7.0<1>:ud    r16.0<1;1,0>:ud   8:w              
        shl (8|M0)               r11.0<1>:d    r11.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              acc2.0<1>:d   r14.0<1;0>:d      -r8.0<1;0>:d      0:w               {I@4}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r22.0<1;1,0>:ud   0x1:uw              {I@4}
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   22:w              
        and (8|M0)    (eq)f1.0   r14.0<1>:d    r7.0<1;1,0>:d     7:w               {I@5}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@2}
(f0.0)  mov (8|M0)               r12.0<1>:d    0:w                              
        add3 (8|M0)              acc2.0<1>:d   r22.0<1;0>:d      -r9.0<1;0>:d      0:w              
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r15.0<1;0>:ud     r4.5<0;0>:ud      r12.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r15.0<1>:ud   r16.0<1;1,0>:ud   12:w              
        shl (8|M0)               r13.0<1>:d    acc2.0<1;1,0>:d   22:w              
        and (8|M0)    (eq)f0.1   r22.0<1>:d    r15.0<1;1,0>:d    7:w               {I@2}
        cmp (8|M0)    (gt)f0.0   r8.0<1>:ud    r14.0<1;1,0>:ud   0x1:uw             
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@3}
(f1.1)  mov (8|M0)               r13.0<1>:d    0:w                              
        shl (8|M0)               r7.0<1>:d     r7.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r11.0<1;0>:ud     r4.5<0;0>:ud      r13.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r13.0<1>:ud   r22.0<1;1,0>:ud   0x1:uw             
        add3 (8|M0)              acc2.0<1>:d   r14.0<1;0>:d      -r8.0<1;0>:d      0:w              
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   16:w              
        shl (8|M0)               r12.0<1>:d    acc2.0<1;1,0>:d   22:w              
        add3 (8|M0)              acc2.0<1>:d   r22.0<1;0>:d      -r13.0<1;0>:d     0:w               {I@4}
        and (8|M0)    (eq)f0.0   r23.0<1>:d    r14.0<1;1,0>:d    7:w               {Compacted,I@3}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@3}
        shl (8|M0)               r20.0<1>:d    acc2.0<1;1,0>:d   22:w              
(f1.0)  mov (8|M0)               r12.0<1>:d    0:w                              
        shl (8|M0)               r15.0<1>:d    r15.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r21.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r7.0<1;0>:ud      r4.5<0;0>:ud      r12.0<1>:ud      {I@3} // s0&s1|s2
        shr (8|M0)               r6.0<1>:ud    r16.0<1;1,0>:ud   20:w               {F@1}
(f0.1)  mov (8|M0)               r20.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r20.0<1>:ud   r15.0<1;0>:ud     r4.5<0;0>:ud      r20.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)    (eq)f1.1   r15.0<1>:d    r6.0<1;1,0>:d     7:w              
        shr (8|M0)               r22.0<1>:ud   r16.0<1;1,0>:ud   24:w              
        add3 (8|M0)              r13.0<1>:d    r23.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        mul (8|M0)               r7.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        and (8|M0)    (eq)f1.0   r23.0<1>:d    r22.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    22:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r15.0<1;1,0>:ud   0x1:uw              {F@1}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r13.0<1>:d    0:w                              
        mul (8|M0)               r8.0<1>:f     acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r20.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r3.0<1>:ud    r14.0<1;0>:ud     r4.5<0;0>:ud      r13.0<1>:ud      {A@1} // s0&s1|s2
        add3 (8|M0)              r20.0<1>:d    r15.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        cmp (8|M0)    (gt)f0.0   r13.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r14.0<1>:ud   r16.0<1;1,0>:ud   28:w              
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f0.1   r14.0<1>:d    r14.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r24.0<1>:d    r23.0<1;0>:d      -r13.0<1;0>:d     0:w              
(f1.1)  mov (8|M0)               r20.0<1>:d    0:w                              
        and (8|M0)    (eq)f0.0   r23.0<1>:d    r17.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@3}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r6.0<1;0>:ud      r4.5<0;0>:ud      r20.0<1>:ud      {I@3} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r20.0<1>:ud   r14.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r13.0<1>:f    acc1.0<1;1,0>:f   r3.0<1;1,0>:f    {Compacted}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@3}
        shr (8|M0)               r3.0<1>:ud    r17.0<1;1,0>:ud   4:w               {F@1}
(f1.0)  mov (8|M0)               r24.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r28.0<1>:ud   r23.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r22.0<1>:d    r22.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              r6.0<1>:d     r14.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@6}
        and (8|M0)    (eq)f1.1   r27.0<1>:d    r3.0<1;1,0>:d     7:w               {I@5}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r22.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {I@3} // s0&s1|s2
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@3}
        add3 (8|M0)              r20.0<1>:d    r23.0<1;0>:d      -r28.0<1;0>:d     0:w              
        mul (8|M0)               r15.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@3}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1052770304:d               {I@2}
        shl (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    22:w               {Compacted,I@2}
(f0.1)  mov (8|M0)               r6.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r27.0<1;1,0>:ud   0x1:uw              {F@1}
        add (8|M0)               r20.0<1>:d    r20.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r20.0<1>:d    0:w                              
        mul (8|M0)               r25.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r20.0<1>:ud      {I@1} // s0&s1|s2
        add3 (8|M0)              r12.0<1>:d    r27.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        shr (8|M0)               r26.0<1>:ud   r17.0<1;1,0>:ud   12:w              
        shr (8|M0)               r23.0<1>:ud   r17.0<1;1,0>:ud   8:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f0.1   r27.0<1>:d    r26.0<1;1,0>:d    7:w               {I@3}
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     28:w               {Compacted}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r16.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       // s0&s1|s2
        and (8|M0)    (eq)f1.0   r30.0<1>:d    r23.0<1;1,0>:d    7:w               {I@5}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@5}
(f1.1)  mov (8|M0)               r12.0<1>:d    0:w                              
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r3.0<1;0>:ud      r4.5<0;0>:ud      r12.0<1>:ud      {A@1} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r27.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f0.0   r20.0<1>:ud   r30.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r29.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,I@4}
        add3 (8|M0)              r28.0<1>:d    r27.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r24.0<1>:d    r30.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        shr (8|M0)               r6.0<1>:ud    r17.0<1;1,0>:ud   20:w               {F@1}
        shr (8|M0)               r30.0<1>:ud   r17.0<1;1,0>:ud   16:w              
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@4}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@4}
(f0.1)  mov (8|M0)               r28.0<1>:d    0:w                              
        shl (8|M0)               r23.0<1>:d    r23.0<1;1,0>:d    28:w               {Compacted}
        and (8|M0)    (eq)f0.0   r31.0<1>:d    r30.0<1;1,0>:d    7:w               {Compacted,I@5}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@5}
        bfn.0xF8 (8|M0)          r28.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {I@4} // s0&s1|s2
(f1.0)  mov (8|M0)               r24.0<1>:d    0:w                              
        and (8|M0)    (eq)f1.1   r26.0<1>:d    r6.0<1;1,0>:d     7:w              
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r23.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r3.0<1>:f     acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r26.0<1;1,0>:ud   0x1:uw              {F@1}
        shr (8|M0)               r27.0<1>:ud   r17.0<1;1,0>:ud   24:w              
        mul (8|M0)               r23.0<1>:f    acc1.0<1;1,0>:f   r28.0<1;1,0>:f   {Compacted}
        add3 (8|M0)              r24.0<1>:d    r31.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r28.0<1>:d    r26.0<1;0>:d      -r9.0<1;0>:d      0:w               {A@1}
        shr (8|M0)               r26.0<1>:ud   r17.0<1;1,0>:ud   28:w              
        and (8|M0)    (eq)f1.0   r31.0<1>:d    r27.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    22:w               {Compacted,I@4}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@4}
        and (8|M0)    (eq)f0.1   r26.0<1>:d    r26.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r30.0<1>:d    r30.0<1;1,0>:d    28:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r24.0<1>:d    r24.0<1;1,0>:d    1052770304:d               {I@5}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@5}
(f0.0)  mov (8|M0)               r24.0<1>:d    0:w                              
(f1.1)  mov (8|M0)               r28.0<1>:d    0:w                              
        mul (8|M0)               r20.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r14.0<1>:ud   r30.0<1;0>:ud     r4.5<0;0>:ud      r24.0<1>:ud      {A@1} // s0&s1|s2
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r6.0<1;0>:ud      r4.5<0;0>:ud      r28.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r24.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f1.1   r28.0<1>:ud   r26.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r27.0<1>:d    r27.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r33.0<1>:f    acc1.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,I@4}
        add3 (8|M0)              r32.0<1>:d    r31.0<1;0>:d      -r24.0<1;0>:d     0:w               {I@3}
        add3 (8|M0)              r6.0<1>:d     r26.0<1;0>:d      -r28.0<1;0>:d     0:w               {I@3}
        and (8|M0)    (eq)f0.0   r31.0<1>:d    r18.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     22:w               {Compacted,I@3}
        mul (8|M0)               r24.0<1>:f    acc1.0<1;1,0>:f   r14.0<1;1,0>:f   {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@2}
        add (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     1052770304:d               {I@2}
        shr (8|M0)               r14.0<1>:ud   r18.0<1;1,0>:ud   4:w               {F@1}
(f1.0)  mov (8|M0)               r32.0<1>:d    0:w                              
(f0.1)  mov (8|M0)               r6.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f1.0   r36.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        and (8|M0)    (eq)f1.1   r35.0<1>:d    r14.0<1;1,0>:d    7:w               {I@4}
        bfn.0xF8 (8|M0)          r6.0<1>:ud    r17.0<1;0>:ud     r4.5<0;0>:ud      r6.0<1>:ud       {I@3} // s0&s1|s2
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r27.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      // s0&s1|s2
        mul (8|M0)               r27.0<1>:f    acc1.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,A@1}
        add3 (8|M0)              r28.0<1>:d    r31.0<1;0>:d      -r36.0<1;0>:d     0:w              
        shr (8|M0)               r6.0<1>:ud    r18.0<1;1,0>:ud   8:w               {F@1}
        mul (8|M0)               r30.0<1>:f    acc1.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r35.0<1;1,0>:ud   0x1:uw              {F@1}
        and (8|M0)    (eq)f1.0   r31.0<1>:d    r6.0<1;1,0>:d     7:w               {I@3}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@3}
(f0.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        add3 (8|M0)              r12.0<1>:d    r35.0<1;0>:d      -r9.0<1;0>:d      0:w               {I@4}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r34.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r36.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r34.0<1>:ud   r18.0<1;1,0>:ud   12:w              
        shl (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    22:w               {Compacted,I@4}
        and (8|M0)    (eq)f0.1   r35.0<1>:d    r34.0<1;1,0>:d    7:w               {I@2}
        shl (8|M0)               r14.0<1>:d    r14.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r12.0<1>:d    r12.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r28.0<1>:d    r31.0<1;0>:d      -r36.0<1;0>:d     0:w              
(f1.1)  mov (8|M0)               r12.0<1>:d    0:w                              
        shr (8|M0)               r31.0<1>:ud   r18.0<1;1,0>:ud   16:w              
        bfn.0xF8 (8|M0)          r2.0<1>:ud    r14.0<1;0>:ud     r4.5<0;0>:ud      r12.0<1>:ud      {I@2} // s0&s1|s2
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r35.0<1;1,0>:ud   0x1:uw             
        and (8|M0)    (eq)f0.0   r38.0<1>:d    r31.0<1;1,0>:d    7:w               {Compacted,I@3}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted}
        shl (8|M0)               r6.0<1>:d     r6.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@2}
        add3 (8|M0)              r32.0<1>:d    r35.0<1;0>:d      -r12.0<1;0>:d     0:w              
(f1.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r12.0<1>:ud   r38.0<1;1,0>:ud   0x1:uw             
        shr (8|M0)               r35.0<1>:ud   r18.0<1;1,0>:ud   24:w              
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r6.0<1;0>:ud      r4.5<0;0>:ud      r28.0<1>:ud      {I@3} // s0&s1|s2
        shl (8|M0)               r31.0<1>:d    r31.0<1;1,0>:d    28:w               {Compacted}
        add3 (8|M0)              r28.0<1>:d    r38.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        and (8|M0)    (eq)f1.0   r38.0<1>:d    r35.0<1;1,0>:d    7:w               {I@4}
        shl (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted}
        add (8|M0)               r28.0<1>:d    r28.0<1;1,0>:d    1052770304:d               {I@2}
(f0.0)  mov (8|M0)               r28.0<1>:d    0:w                              
        shl (8|M0)               r34.0<1>:d    r34.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r36.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r37.0<1>:f    acc0.0<1;1,0>:f   r2.0<1;1,0>:f    {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@4}
        bfn.0xF8 (8|M0)          r26.0<1>:ud   r31.0<1;0>:ud     r4.5<0;0>:ud      r28.0<1>:ud      {A@2} // s0&s1|s2
        shr (8|M0)               r2.0<1>:ud    r18.0<1;1,0>:ud   20:w               {F@1}
(f0.1)  mov (8|M0)               r32.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f0.0   r28.0<1>:ud   r38.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r34.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      {I@2} // s0&s1|s2
        and (8|M0)    (eq)f1.1   r34.0<1>:d    r2.0<1;1,0>:d     7:w              
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add3 (8|M0)              r40.0<1>:d    r38.0<1;0>:d      -r28.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    28:w               {Compacted}
        cmp (8|M0)    (gt)f0.1   r9.0<1>:ud    r34.0<1;1,0>:ud   0x1:uw              {A@1}
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted,I@3}
        shr (8|M0)               r31.0<1>:ud   r18.0<1;1,0>:ud   28:w              
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@2}
(f1.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        mul (8|M0)               acc1.0<1>:f   acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        and (8|M0)    (eq)f0.1   r31.0<1>:d    r31.0<1;1,0>:d    7:w               {I@3}
        add3 (8|M0)              r32.0<1>:d    r34.0<1;0>:d      -r9.0<1;0>:d      0:w               {F@1}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r35.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {I@3} // s0&s1|s2
        and (8|M0)    (eq)f0.0   r35.0<1>:d    r19.0<1;1,0>:d    7:w               {Compacted}
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r2.0<1>:d     r2.0<1;1,0>:d     28:w               {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r32.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r40.0<1>:ud   r35.0<1;1,0>:ud   0x1:uw             
        cmp (8|M0)    (gt)f1.1   r41.0<1>:ud   r31.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r28.0<1>:f    acc0.0<1;1,0>:f   r26.0<1;1,0>:f   {Compacted}
        shr (8|M0)               r26.0<1>:ud   r19.0<1;1,0>:ud   4:w               {F@1}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r2.0<1;0>:ud      r4.5<0;0>:ud      r32.0<1>:ud      {I@4} // s0&s1|s2
        add3 (8|M0)              r32.0<1>:d    r31.0<1;0>:d      -r41.0<1;0>:d     0:w               {I@3}
        and (8|M0)    (eq)f1.1   r39.0<1>:d    r26.0<1;1,0>:d    7:w               {I@3}
        add3 (8|M0)              r41.0<1>:d    r35.0<1;0>:d      -r40.0<1;0>:d     0:w              
        shl (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    22:w               {Compacted,I@3}
        shl (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    22:w               {Compacted,I@2}
        shl (8|M0)               r38.0<1>:d    r19.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r44.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r32.0<1>:d    r32.0<1;1,0>:d    1052770304:d               {I@3}
        add (8|M0)               r41.0<1>:d    r41.0<1;1,0>:d    1052770304:d               {I@3}
(f0.1)  mov (8|M0)               r32.0<1>:d    0:w                              
(f0.0)  mov (8|M0)               r41.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f0.1   r12.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw              {F@1}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r38.0<1;0>:ud     r4.5<0;0>:ud      r41.0<1>:ud      {I@2} // s0&s1|s2
        shr (8|M0)               r38.0<1>:ud   r19.0<1;1,0>:ud   12:w              
        mul (8|M0)               r2.0<1>:f     acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        shr (8|M0)               r35.0<1>:ud   r19.0<1;1,0>:ud   8:w              
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r12.0<1;0>:d     0:w               {A@1}
        and (8|M0)    (eq)f0.1   r39.0<1>:d    r38.0<1;1,0>:d    7:w               {I@3}
        and (8|M0)    (eq)f1.0   r42.0<1>:d    r35.0<1;1,0>:d    7:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@3}
        shl (8|M0)               r26.0<1>:d    r26.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        cmp (8|M0)    (gt)f1.1   r48.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r18.0<1;0>:ud     r4.5<0;0>:ud      r32.0<1>:ud      // s0&s1|s2
        cmp (8|M0)    (gt)f0.0   r45.0<1>:ud   r42.0<1;1,0>:ud   0x1:uw             
        mul (8|M0)               r34.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted,I@2}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r26.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {F@1} // s0&s1|s2
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r48.0<1;0>:d     0:w              
        add3 (8|M0)              r40.0<1>:d    r42.0<1;0>:d      -r45.0<1;0>:d     0:w               {I@3}
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@2}
        shr (8|M0)               r42.0<1>:ud   r19.0<1;1,0>:ud   16:w              
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@3}
        and (8|M0)    (eq)f0.0   r43.0<1>:d    r42.0<1;1,0>:d    7:w               {Compacted,I@3}
(f0.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r38.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {I@2} // s0&s1|s2
        shr (8|M0)               r38.0<1>:ud   r19.0<1;1,0>:ud   20:w              
        shl (8|M0)               r35.0<1>:d    r35.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@4}
        and (8|M0)    (eq)f1.1   r39.0<1>:d    r38.0<1;1,0>:d    7:w               {I@3}
(f1.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        cmp (8|M0)    (gt)f1.0   r48.0<1>:ud   r43.0<1;1,0>:ud   0x1:uw             
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r35.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {I@2} // s0&s1|s2
        shl (8|M0)               r42.0<1>:d    r42.0<1;1,0>:d    28:w               {Compacted}
        mul (8|M0)               r26.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted,I@2}
        add3 (8|M0)              r40.0<1>:d    r43.0<1;0>:d      -r48.0<1;0>:d     0:w              
        cmp (8|M0)    (gt)f0.1   r12.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw              {F@1}
        shr (8|M0)               r43.0<1>:ud   r19.0<1;1,0>:ud   24:w              
        shl (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    22:w               {Compacted,I@3}
        and (8|M0)    (eq)f1.0   r46.0<1>:d    r43.0<1;1,0>:d    7:w               {I@2}
        mul (8|M0)               r35.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r40.0<1>:d    r40.0<1;1,0>:d    1052770304:d               {I@2}
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r12.0<1;0>:d     0:w               {F@1}
(f0.0)  mov (8|M0)               r40.0<1>:d    0:w                              
        shr (8|M0)               r39.0<1>:ud   r19.0<1;1,0>:ud   28:w              
        mul (8|M0)               r41.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        bfn.0xF8 (8|M0)          r31.0<1>:ud   r42.0<1;0>:ud     r4.5<0;0>:ud      r40.0<1>:ud      {A@1} // s0&s1|s2
        and (8|M0)    (eq)f0.1   r39.0<1>:d    r39.0<1;1,0>:d    7:w               {I@2}
        cmp (8|M0)    (gt)f0.0   r40.0<1>:ud   r46.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted}
        shl (8|M0)               r38.0<1>:d    r38.0<1;1,0>:d    28:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@2}
(f1.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        add3 (8|M0)              r48.0<1>:d    r46.0<1;0>:d      -r40.0<1;0>:d     0:w              
        cmp (8|M0)    (gt)f1.1   r49.0<1>:ud   r39.0<1;1,0>:ud   0x1:uw             
        shl (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    22:w               {Compacted,I@2}
        mul (8|M0)               r45.0<1>:f    acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        shl (8|M0)               r43.0<1>:d    r43.0<1;1,0>:d    28:w               {Compacted}
        bfn.0xF8 (8|M0)          r32.0<1>:ud   r38.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {F@1} // s0&s1|s2
        add (8|M0)               r48.0<1>:d    r48.0<1;1,0>:d    1052770304:d               {I@3}
        add3 (8|M0)              r9.0<1>:d     r39.0<1;0>:d      -r49.0<1;0>:d     0:w              
(f1.0)  mov (8|M0)               r48.0<1>:d    0:w                              
        shl (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     22:w               {Compacted,I@2}
        bfn.0xF8 (8|M0)          r12.0<1>:ud   r43.0<1;0>:ud     r4.5<0;0>:ud      r48.0<1>:ud      {I@2} // s0&s1|s2
        shl (8|M0)               r43.0<1>:d    r103.0<1;1,0>:d   4:w               {Compacted}
        add (8|M0)               r9.0<1>:d     r9.0<1;1,0>:d     1052770304:d               {I@3}
// Dot products: for each j = 0..7 and head h, send: SLM load of query[h * 64 + j * 8 + lane] (float4, address h * 1024 +
// j * 128 + lane * 16) and dot(key[j], query) added to score[h] (mul then mads); the SLM loads run from here to line 1067,
// issued in the order the registers free up.
        send.slm (8|M0)          r58      r43     null:0  0x0            0x02403500           {A@2,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
(f0.1)  mov (8|M0)               r9.0<1>:d     0:w                              
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    1024:w               {Compacted}
        bfn.0xF8 (8|M0)          r9.0<1>:ud    r19.0<1;0>:ud     r4.5<0;0>:ud      r9.0<1>:ud       {I@2} // s0&s1|s2
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    2048:w              
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@3,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r66      r19     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r46.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    3072:w               {$11.src}
        mad (8|M0)               r39.0<1>:f    r46.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r38.0<1>:f    acc0.0<1;1,0>:f   r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r47.0<1>:f    r39.0<1;0>:f      r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@2}
        mul (8|M0)               r17.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               r48.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r58      r16     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r12.0<1>:f    r17.0<1;0>:f      r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r68.0<1>:f       {Compacted}
        mul (8|M0)               r42.0<1>:f    acc0.0<1;1,0>:f   r9.0<1;1,0>:f    {Compacted}
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    4096:w              
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    5120:w               {$2.src}
        mad (8|M0)               r9.0<1>:f     r12.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r47.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r67.0<1>:f       {Compacted,F@3}
        mul (8|M0)               r40.0<1>:f    acc0.0<1;1,0>:f   r31.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc0.0<1>:f   acc0.0<1;1,0>:f   r32.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r31.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r66      r16     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r8.0<1;0>:f       r62.0<1>:f       {Compacted}
        send.slm (8|M0)          r62      r19     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r12.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r18.0<1>:f    r10.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r9.0<1>:f     r12.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@2}
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    6144:w               {$4.src}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r17.0<1>:f    r10.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r58      r19     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r7.0<1;0>:f       r68.0<1>:f       {Compacted}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    7168:w              
        add (8|M0)               r19.0<1>:d    r43.0<1;1,0>:d    128:w               {Compacted,$7.src}
        mad (8|M0)               r47.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r12.0<1>:f    r10.0<1;0>:f      r21.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        add (8|M0)               r49.0<1>:f    r48.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r32.0<1>:f    r31.0<1;1,0>:f    0.0:f               {Compacted}
        add (8|M0)               r48.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r31.0<1>:f    r47.0<1;0>:f      r8.0<1;0>:f       r62.0<1>:f       {Compacted,F@5}
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r17.0<1>:f    r12.0<1;0>:f      r8.0<1;0>:f       r66.0<1>:f       {Compacted}
        send.slm (8|M0)          r66      r19     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               r39.0<1>:f    acc3.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r50.0<1>:f    r31.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r7.0<1;0>:f       r60.0<1>:f       {Compacted,F@2}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    2176:w               {$11.src}
        mad (8|M0)               r31.0<1>:f    r46.0<1;0>:f      r21.0<1;0>:f      r59.0<1>:f       {Compacted,F@1}
        mul (8|M0)               r9.0<1>:f     acc3.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               r39.0<1>:f    acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1152:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   r31.0<1;0>:f      r8.0<1;0>:f       r58.0<1>:f       {Compacted,F@3}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r70      r11     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r46.0<1>:f    r39.0<1;0>:f      r15.0<1;0>:f      r68.0<1>:f       {Compacted,F@2}
        add (8|M0)               r53.0<1>:f    acc3.0<1;1,0>:f   0.0:f               {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3200:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   r46.0<1;0>:f      r25.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        mad (8|M0)               r10.0<1>:f    r9.0<1;0>:f       r7.0<1;0>:f       r64.0<1>:f       {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r21.0<1;0>:f      r63.0<1>:f       {Compacted}
        mul (8|M0)               r9.0<1>:f     acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r51.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r8.0<1;0>:f       r62.0<1>:f      
        send.slm (8|M0)          r62      r16     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r15.0<1;0>:f      r72.0<1>:f       {Compacted}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    4224:w               {$4.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r71.0<1>:f      
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r70.0<1>:f      
        send.slm (8|M0)          r70      r16     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r9.0<1>:f     r8.0<1;0>:f       r15.0<1;0>:f      r68.0<1>:f       {Compacted}
        add (8|M0)               r12.0<1>:f    r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    6272:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   r9.0<1;0>:f       r25.0<1;0>:f      r67.0<1>:f       {Compacted,F@2}
        add (8|M0)               r54.0<1>:f    r17.0<1;1,0>:f    0.0:f               {Compacted}
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r17.0<1;0>:f      r15.0<1;0>:f      r64.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5248:w              
        mul (8|M0)               r17.0<1>:f    acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r55.0<1>:f    r49.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r19.0<1>:f    r17.0<1;0>:f      r15.0<1;0>:f      r72.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r62.0<1>:f      
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    256:w               {Compacted,$11.src}
        mul (8|M0)               acc3.0<1>:f   acc2.0<1;1,0>:f   r69.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               r21.0<1>:f    r19.0<1;0>:f      r25.0<1;0>:f      r71.0<1>:f       {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7296:w               {$15.src}
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r58      r16     null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r39.0<1>:f    r32.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r15.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               r31.0<1>:f    r21.0<1;0>:f      r13.0<1;0>:f      r70.0<1>:f       {Compacted,F@3}
        send.slm (8|M0)          r70      r11     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1280:w               {Compacted,$3.src}
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r65.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r32.0<1>:f    r50.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r31.0<1>:f    acc3.0<1;0>:f     r13.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r8.0<1;0>:f       r15.0<1;0>:f      r64.0<1>:f       {Compacted}
        mul (8|M0)               r17.0<1>:f    r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$2.dst}
        mul (8|M0)               r8.0<1>:f     acc2.0<1;1,0>:f   r73.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r25.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r18.0<1>:f    r48.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   r17.0<1;0>:f      r3.0<1;0>:f       r60.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r13.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               r9.0<1>:f     r8.0<1;0>:f       r15.0<1;0>:f      r72.0<1>:f       {Compacted,F@5}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3328:w               {$4.src}
        mad (8|M0)               r21.0<1>:f    acc2.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r46.0<1>:f    r51.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    2304:w               {F@4}
        mad (8|M0)               acc2.0<1>:f   r9.0<1;0>:f       r25.0<1;0>:f      r71.0<1>:f       {Compacted}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r74      r15     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r47.0<1>:f    r53.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r68.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r13.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               r31.0<1>:f    r21.0<1;0>:f      r20.0<1;0>:f      r58.0<1>:f       {Compacted,F@7}
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r15.0<1>:d    r43.0<1;1,0>:d    4352:w               {$7.src}
        add (8|M0)               r48.0<1>:f    r54.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r15     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r76.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5376:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        mul (8|M0)               r16.0<1>:f    r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r13.0<1>:f    r12.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        send.slm (8|M0)          r74      r11     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               r10.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r3.0<1;0>:f       r68.0<1>:f       {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6400:w              
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7424:w               {$2.src}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@2,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    384:w               {Compacted,$3.src}
        add (8|M0)               r49.0<1>:f    r55.0<1;1,0>:f    r31.0<1;1,0>:f   {Compacted}
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r22.0<1>:f    r39.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               r21.0<1>:f    acc3.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r23.0<1;1,0>:f    r77.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r12.0<1>:f    r18.0<1;1,0>:f    r10.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r3.0<1;0>:f       r76.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r23.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r25.0<1>:f    r32.0<1;1,0>:f    r21.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r29.0<1;0>:f      r75.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r3.0<1;0>:f       r60.0<1>:f      
        mul (8|M0)               r21.0<1>:f    r23.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$7.dst}
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r74.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r29.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               r18.0<1>:f    r21.0<1;0>:f      r3.0<1;0>:f       r68.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r15.0<1>:f    r10.0<1;0>:f      r30.0<1;0>:f      r56.0<1>:f       {Compacted,F@4}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1408:w               {Compacted}
        add (8|M0)               r8.0<1>:f     r46.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r20.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r18.0<1;0>:f      r29.0<1;0>:f      r67.0<1>:f       {Compacted,F@4}
        mad (8|M0)               r16.0<1>:f    r15.0<1;0>:f      r33.0<1;0>:f      r55.0<1>:f       {Compacted,F@4}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r19.0<1>:f    r47.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r20.0<1;0>:f      r66.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3456:w               {$11.src}
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r24.0<1;0>:f      r54.0<1>:f       {Compacted,F@3}
        add (8|M0)               r32.0<1>:f    r48.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r39.0<1>:f    r49.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2432:w              
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$11.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r70      r9      null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4480:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r64.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r63.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r48.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6528:w               {$3.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r47.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r73.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r21.0<1>:f    r13.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               r13.0<1>:f    acc2.0<1;0>:f     r24.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5504:w              
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r30.0<1;0>:f      r72.0<1>:f       {Compacted}
        mul (8|M0)               acc2.0<1>:f   r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$3.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r62      r11     null:0  0x0            0x02403500           {$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r71.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r30.0<1;0>:f      r56.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7552:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r70.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r55.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r27.0<1;1,0>:f    r49.0<1;1,0>:f   {Compacted,$4.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r30.0<1;0>:f      r48.0<1>:f       {Compacted}
        mul (8|M0)               r3.0<1>:f     r27.0<1;1,0>:f    r65.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1536:w               {Compacted,$11.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r47.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   r3.0<1;0>:f       r30.0<1;0>:f      r64.0<1>:f       {Compacted,F@3}
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r24.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r20.0<1>:f    r12.0<1;1,0>:f    r13.0<1;1,0>:f   {Compacted}
        mul (8|M0)               acc3.0<1>:f   r27.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r33.0<1;0>:f      r63.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    512:w               {Compacted}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r30.0<1;0>:f      r56.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r24.0<1;0>:f      r62.0<1>:f      
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r18.0<1>:f    r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r33.0<1;0>:f      r55.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2560:w               {$2.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r24.0<1;0>:f      r54.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3584:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r48.0<1>:f      
        add (8|M0)               r13.0<1>:f    r32.0<1;1,0>:f    acc3.0<1;1,0>:f 
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r47.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4608:w               {$3.src}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r61.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r9      null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r60.0<1>:f      
        add (8|M0)               r25.0<1>:f    r19.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mul (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r59.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r6.0<1;0>:f       r32.0<1>:f       {Compacted,F@4}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
        mul (8|M0)               r10.0<1>:f    acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r31.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5632:w              
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6656:w              
        add (8|M0)               r19.0<1>:f    r39.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted,F@5}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r36.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               r16.0<1>:f    r10.0<1;0>:f      r6.0<1;0>:f       r48.0<1>:f       {Compacted,F@5}
        send.slm (8|M0)          r30      r11     null:0  0x0            0x02403500           {A@2,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r24.0<1>:f    r21.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        add (8|M0)               r27.0<1>:f    r23.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7680:w               {$11.src}
        mad (8|M0)               r12.0<1>:f    acc2.0<1;0>:f     r36.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   r16.0<1;0>:f      r37.0<1;0>:f      r47.0<1>:f       {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    640:w               {Compacted,$15.src}
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        send.slm (8|M0)          r46      r11     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2688:w               {$3.src}
        mul (8|M0)               acc2.0<1>:f   acc1.0<1;1,0>:f   r33.0<1;1,0>:f   {Compacted,$11.dst}
        mul (8|M0)               acc3.0<1>:f   acc1.0<1;1,0>:f   r57.0<1;1,0>:f   {Compacted,$15.dst}
        sync.nop                             null                             {Compacted,I@1}
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r6.0<1;0>:f       r32.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r6.0<1;0>:f       r56.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   acc1.0<1;1,0>:f   r49.0<1;1,0>:f   {Compacted,$2.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1664:w               {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r37.0<1;0>:f      r31.0<1>:f      
        mul (8|M0)               r10.0<1>:f    r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r37.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r6.0<1;0>:f       r48.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r12.0<1;1,0>:f   {Compacted}
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r36.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r36.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   r10.0<1;0>:f      r2.0<1;0>:f       r60.0<1>:f       {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r37.0<1;0>:f      r47.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3712:w               {$7.src}
        add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r36.0<1;0>:f      r46.0<1>:f      
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r18.0<1>:f    r13.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r17.0<1>:f    acc3.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r68.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5760:w               {$11.src}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               r15.0<1>:f    acc2.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4736:w              
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r60.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6784:w               {$2.src}
        mul (8|M0)               acc3.0<1>:f   r34.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        add (8|M0)               r12.0<1>:f    r24.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r2.0<1;0>:f       r68.0<1>:f      
        add (8|M0)               r25.0<1>:f    r19.0<1;1,0>:f    r17.0<1;1,0>:f   {Compacted}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    768:w               {Compacted,$3.src}
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r44.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r3.0<1>:f     acc3.0<1;0>:f     r28.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7808:w              
        mul (8|M0)               acc1.0<1>:f   r34.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        add (8|M0)               r16.0<1>:f    r27.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r2.0<1;0>:f       r60.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r44.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    1792:w               {Compacted,$7.src}
        add (8|M0)               r19.0<1>:f    r23.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r28.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    3840:w               {$11.src}
        mul (8|M0)               acc2.0<1>:f   r34.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r23.0<1>:f    r22.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               r15.0<1>:f    acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r11     null:0  0x0            0x02403500           {A@1,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r2.0<1;0>:f       r56.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    r3.0<1;1,0>:f    {Compacted}
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r44.0<1;0>:f      r55.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    2816:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r28.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        send.slm (8|M0)          r54      r9      null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    4864:w               {$2.src}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        send.slm (8|M0)          r58      r9      null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r20.0<1>:f    r18.0<1;1,0>:f    acc2.0<1;1,0>:f 
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    6912:w               {$3.src}
        add (8|M0)               r8.0<1>:f     r12.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r35.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               r2.0<1>:f     acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        send.slm (8|M0)          r66      r9      null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r26.0<1;0>:f      r56.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    5888:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r45.0<1;0>:f      r55.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        add (8|M0)               r22.0<1>:f    r25.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r41.0<1;0>:f      r54.0<1>:f      
        send.slm (8|M0)          r54      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r69.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    7936:w               {$7.src}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r68.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        send.slm (8|M0)          r58      r11     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r67.0<1>:f      
        add (8|M0)               r18.0<1>:f    r16.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r15.0<1>:f    r19.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r66.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r35.0<1;1,0>:f    r57.0<1;1,0>:f   {Compacted,$7.dst}
        add (8|M0)               r9.0<1>:d     r43.0<1;1,0>:d    896:w               {Compacted}
        add (8|M0)               r19.0<1>:f    r23.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r23.0<1>:d    r43.0<1;1,0>:d    1920:w               {Compacted,F@1}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r26.0<1;0>:f      r56.0<1>:f      
        sync.nop                             null                             {Compacted,I@2}
        send.slm (8|M0)          r30      r9      null:0  0x0            0x02403500           {$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r35.0<1;1,0>:f    r61.0<1;1,0>:f   {Compacted,$11.dst}
        send.slm (8|M0)          r34      r23     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        add (8|M0)               r3.0<1>:f     r17.0<1;1,0>:f    r2.0<1;1,0>:f    {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r45.0<1;0>:f      r55.0<1>:f      
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r41.0<1;0>:f      r54.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r26.0<1;0>:f      r60.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r45.0<1;0>:f      r59.0<1>:f      
        add (8|M0)               r17.0<1>:f    r21.0<1;1,0>:f    acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r41.0<1;0>:f      r58.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
        add (8|M0)               r21.0<1>:f    r20.0<1;1,0>:f    acc3.0<1;1,0>:f 
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    2944:w              
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        send.slm (8|M0)          r26      r16     null:0  0x0            0x02403500           {A@1,$3} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
        add (8|M0)               r20.0<1>:d    r43.0<1;1,0>:d    3968:w               {F@3}
        add (8|M0)               r11.0<1>:d    r43.0<1;1,0>:d    4992:w              
        mad (8|M0)               r14.0<1>:f    acc1.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        send.slm (8|M0)          r30      r20     null:0  0x0            0x02403500           {A@1,$4} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
        send.slm (8|M0)          r34      r11     null:0  0x0            0x02403500           {A@1,$7} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$3.dst}
        add (8|M0)               r16.0<1>:d    r43.0<1;1,0>:d    6016:w              
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r28.0<1>:f      
        add (8|M0)               r115.0<1>:f   r8.0<1;1,0>:f     acc2.0<1;1,0>:f 
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$4.dst}
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$7.dst}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r40.0<1;0>:f      r26.0<1>:f      
        send.slm (8|M0)          r26      r16     null:0  0x0            0x02403500           {A@1,$11} // wr:1+0, rd:4; load.slm.d32x4.a32
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
        add (8|M0)               r114.0<1>:f   r18.0<1;1,0>:f    acc3.0<1;1,0>:f 
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
        add (8|M0)               r113.0<1>:f   r3.0<1;1,0>:f     acc2.0<1;1,0>:f 
        add (8|M0)               r116.0<1>:f   r15.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r8.0<1>:d     r43.0<1;1,0>:d    7040:w              
        add (8|M0)               r13.0<1>:d    r43.0<1;1,0>:d    8064:w              
        send.slm (8|M0)          r30      r8      null:0  0x0            0x02403500           {A@2,$15} // wr:1+0, rd:4; load.slm.d32x4.a32
        send.slm (8|M0)          r34      r13     null:0  0x0            0x02403500           {A@1,$2} // wr:1+0, rd:4; load.slm.d32x4.a32
        mul (8|M0)               acc1.0<1>:f   r42.0<1;1,0>:f    r29.0<1;1,0>:f   {Compacted,$11.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r38.0<1;0>:f      r28.0<1>:f      
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     acc0.0<1;0>:f     r27.0<1>:f      
        mul (8|M0)               acc2.0<1>:f   r42.0<1;1,0>:f    r33.0<1;1,0>:f   {Compacted,$15.dst}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r26.0<1>:f      
        mul (8|M0)               acc3.0<1>:f   r42.0<1;1,0>:f    r37.0<1;1,0>:f   {Compacted,$2.dst}
(W)     mov (8|M0)               r3.0<1>:f     0.0:f                               {Compacted}
        add (8|M0)               r3.0<1>:f     r22.0<1;1,0>:f    r14.0<1;1,0>:f   {Compacted}
        mad (8|M0)               acc2.0<1>:f   acc2.0<1;0>:f     r38.0<1;0>:f      r32.0<1>:f      
        mad (8|M0)               acc3.0<1>:f   acc3.0<1;0>:f     r38.0<1;0>:f      r36.0<1>:f      
// Per head: the 8 lanes' partial scores are added, SIMD4 then scalar (r8, r9), the sum in r5.0.
(W)     mov (4|M0)               r8.0<1>:ud    r3.4<1;1,0>:ud                   {F@3}
        add (8|M0)               r112.0<1>:f   r17.0<1;1,0>:f    acc1.0<1;1,0>:f 
        mad (8|M0)               acc1.0<1>:f   acc2.0<1;0>:f     acc0.0<1;0>:f     r31.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc3.0<1;0>:f     acc0.0<1;0>:f     r35.0<1>:f      
(W)     add (4|M0)               r9.0<1>:f     r3.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
        mad (8|M0)               acc1.0<1>:f   acc1.0<1;0>:f     r40.0<1;0>:f      r30.0<1>:f      
        mad (8|M0)               acc0.0<1>:f   acc0.0<1;0>:f     r40.0<1;0>:f      r34.0<1>:f      
(W)     add (1|M0)               r9.4<1>:f     r9.0<0;1,0>:f     r9.2<0;1,0>:f    {F@3}
(W)     add (1|M0)               r9.5<1>:f     r9.1<0;1,0>:f     r9.3<0;1,0>:f   
        add (8|M0)               r111.0<1>:f   r19.0<1;1,0>:f    acc1.0<1;1,0>:f 
        add (8|M0)               r110.0<1>:f   r21.0<1;1,0>:f    acc0.0<1;1,0>:f 
(W)     add (1|M0)               r5.0<1>:f     r9.4<0;1,0>:f     r9.5<0;1,0>:f    {F@3}
(~f1.1) goto (8|M0)                          L14208                  L14208                
L14152:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
// Lane 0 stores coeff[i * 8 + h] = sum * 0.0625 (1 / sqrt(256)) at 0x2000 + i * 32 + h * 4; the same for each of the
// 8 heads (stores at 1095, 1111, 1127, 1143, 1159, 1175, 1191, 1207).
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8192:w               {I@1}
// send: SLM store coeff[i * 8 + 0] (single lane).
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14208:
        join (8|M0)                          L15696                                
L14224:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$3.src}
        mov (8|M0)               r2.0<1>:ud    r115.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14408                  L14408                
L14352:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8196:w               {I@1}
// send: SLM store coeff[i * 8 + 1].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$4} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14408:
        join (8|M0)                          L15696                                
L14424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$4.src}
        mov (8|M0)               r2.0<1>:ud    r114.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14608                  L14608                
L14552:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8200:w               {I@1}
// send: SLM store coeff[i * 8 + 2].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14608:
        join (8|M0)                          L15696                                
L14624:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$7.src}
        mov (8|M0)               r2.0<1>:ud    r113.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L14808                  L14808                
L14752:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8204:w               {I@1}
// send: SLM store coeff[i * 8 + 3].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L14808:
        join (8|M0)                          L15696                                
L14824:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$11.src}
        mov (8|M0)               r2.0<1>:ud    r116.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15008                  L15008                
L14952:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8208:w               {I@1}
// send: SLM store coeff[i * 8 + 4].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$15} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15008:
        join (8|M0)                          L15696                                
L15024:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$15.src}
        mov (8|M0)               r2.0<1>:ud    r112.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15208                  L15208                
L15152:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8212:w               {I@1}
// send: SLM store coeff[i * 8 + 5].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$2} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15208:
        join (8|M0)                          L15696                                
L15224:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$2.src}
        mov (8|M0)               r2.0<1>:ud    r111.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15408                  L15408                
L15352:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8216:w               {I@1}
// send: SLM store coeff[i * 8 + 6].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$5} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15408:
        join (8|M0)                          L15696                                
L15424:
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$5.src}
        mov (8|M0)               r2.0<1>:ud    r110.0<1;1,0>:ud                
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@1}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.0<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
(~f1.1) goto (8|M0)                          L15608                  L15608                
L15552:
(W)     shl (1|M0)               r2.1<1>:d     r80.2<0;1,0>:d    5:w              
(W)     mul (1|M0)               r2.0<1>:f     r5.0<0;1,0>:f     0.0625:f               {Compacted,F@1}
(W)     add (1|M0)               r3.0<1>:d     r2.1<0;1,0>:d     8220:w               {I@1}
// send: SLM store coeff[i * 8 + 7].
(W)     send.slm (1|M0)          null     r3      r2:1    0x0            0x02008504           {A@1,$1} // wr:1+1, rd:0; store.slm.d32x1t.a32
L15608:
        join (8|M0)                          L15696                                
L15624:
(W)     add (1|M0)               r5.0<1>:d     r80.2<0;1,0>:d    16:w               {Compacted}
// i += 16; next key while i < here.
(W)     cmp (8|M0)    (lt)f1.1   null<1>:ud    r5.0<0;1,0>:ud    r4.6<0;1,0>:ud   {I@1}
(~f1.1) goto (8|M0)                          L15696                  L15696                
L15664:
(W)     mov (1|M0)               r80.2<1>:d    r5.0<0;1,0>:d                   
(W)     jmpi                                 L3184                                
// Scores done. SLM fence and barrier: coeff complete.
L15696:
        join (8|M0)                          L18368                                
L15712:
        sync.allrd                           ($1,$2,$3,$4,$5,$7,$11,$15)                
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$0.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$8} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
// Softmax, subgroups 0..7 (one per head): lane L covers keys L, L + 8, ... of the chunk.
(W)     cmp (8|M0)    (lt)f1.0   null<1>:uw    r79.28<0;1,0>:ub  0x8:uw             
(~f1.0) goto (8|M0)                          L16944                  L16944                
L15848:
        cmp (8|M0)    (gt)f0.0   null<1>:ud    r80.3<0;1,0>:ud   r103.0<1;1,0>:ud
(f0.0)  goto (8|M0)                          L15904                  L15904                
L15880:
        mov (8|M0)               r109.0<1>:f   -inf:f                               {Compacted}
        goto (8|M0)                          L15904                  L16096                
// Peak: local_peak = max over the lane's keys of coeff[key * 8 + subgroup], then max over the 8 lanes (SIMD4, 2, 1 selects),
// then max with peak[subgroup] (loaded): next.
L15904:
        join (8|M0)                          L16096                                
L15920:
        mov (8|M0)               r104.0<1>:d   r103.0<1;1,0>:d                 
        mov (8|M0)               r109.0<1>:f   -inf:f                               {Compacted}
L15944:
        shl (8|M0)               r2.0<1>:d     r104.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r4.7<0;1,0>:d     2:w               {Compacted,$8.src}
        add (8|M0)               r106.0<1>:d   r104.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@2}
        cmp (8|M0)    (lt)f0.1   null<1>:ud    r106.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
// send: SLM load coeff[i * 8 + subgroup].
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@1,$9} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$9.dst}
        sel (8|M0)    (ge)f0.0   r109.0<1>:f   r109.0<1;1,0>:f   r6.0<1;1,0>:f    {Compacted,F@1}
(~f0.1) goto (8|M0)                          L16096                  L16096                
L16064:
        mov (8|M0)               r104.0<1>:d   r106.0<1;1,0>:d                 
(W)     jmpi                                 L15944                                
L16096:
        join (8|M0)                          L16944                                
L16112:
(W)     shl (1|M0)               r2.0<2>:b     r78.8<0;1,0>:b    2:w              
(W)     mov (8|M0)               r3.0<1>:f     -inf:f                               {Compacted,$8.src}
        mov (8|M0)               r3.0<1>:f     r109.0<1;1,0>:f                  {Compacted,F@2}
(W)     mov (1|M0)               r80.2<1>:d    r2.0<0;1,0>:ub                   {I@1}
(W)     mov (4|M0)               r6.0<1>:ud    r3.4<1;1,0>:ud                   {F@1}
        sync.allrd                           ($5,$6,$10,$14)                
(W)     or (1|M0)                r12.0<1>:d    r80.2<0;1,0>:d    10240:w               {I@2}
(W)     sel (4|M0)    (ge)f0.0   r7.0<1>:f     r3.0<1;1,0>:f     r6.0<1;1,0>:f    {I@2}
        sync.nop                             null                             {Compacted,I@1}
// send: SLM load peak[subgroup] (0x2800 + subgroup * 4).
(W)     send.slm (1|M0)          r11      r12     null:0  0x0            0x02108500           {$10} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (2|M0)               r8.0<1>:ud    r7.2<1;1,0>:ud                   {F@1}
        sync.nop                             null                             {Compacted,$9.src}
(W)     sel (2|M0)    (ge)f0.0   r9.0<1>:f     r7.0<1;1,0>:f     r8.0<1;1,0>:f    {I@1}
(W)     sel (1|M0)    (ge)f0.0   r5.7<1>:f     r9.0<0;1,0>:f     r9.1<0;1,0>:f    {F@1}
        sync.nop                             null                             {Compacted,$10.dst}
(W)     sel (1|M0)    (ge)f0.0   r5.0<1>:f     r11.0<0;1,0>:f    r5.7<0;1,0>:f    {F@1}
(f0.0)  goto (8|M0)                          L16368                  L16368                
L16344:
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
        goto (8|M0)                          L16368                  L16632                
// Weights: weight = exp2((coeff - next) * log2 e) (math.exp), written back to coeff and added.
L16368:
        join (8|M0)                          L16632                                
L16384:
        mov (8|M0)               r105.0<1>:d   r103.0<1;1,0>:d                 
        mov (8|M0)               r108.0<1>:f   0.0:f                               {Compacted}
L16408:
        sync.nop                             null                             {Compacted,$12.src}
        shl (8|M0)               r2.0<1>:d     r105.0<1;1,0>:d   5:w               {Compacted,I@1}
(W)     shl (1|M0)               r3.0<1>:d     r4.7<0;1,0>:d     2:w               {Compacted}
        add (8|M0)               r107.0<1>:d   r105.0<1;1,0>:d   8:w               {Compacted}
        or (8|M0)                acc0.0<1>:d   r2.0<1;1,0>:d     r3.0<0;1,0>:d    {I@2}
        cmp (8|M0)    (lt)f0.0   null<1>:ud    r107.0<1;1,0>:ud  r4.6<0;1,0>:ud   {I@2}
        add (8|M0)               r2.0<1>:d     acc0.0<1;1,0>:d   8192:w              
// send: SLM load coeff[i * 8 + subgroup].
        send.slm (8|M0)          r6       r2      null:0  0x0            0x02100500           {A@1,$14} // wr:1+0, rd:1; load.slm.d32.a32
        sync.nop                             null                             {Compacted,$14.dst}
        add (8|M0)               acc0.0<1>:f   r6.0<1;1,0>:f     -r5.0<0;1,0>:f   {Compacted,F@3}
        mul (8|M0)               r6.0<1>:f     acc0.0<1;1,0>:f   1.442695e+00:f              
        math.exp (8|M0)          r7.0<1>:f     r6.0<1;1,0>:f                    {@1,$0}
        sync.nop                             null                             {Compacted,$0.dst}
// send: SLM store coeff[i * 8 + subgroup] = weight.
        send.slm (8|M0)          null     r2      r7:1    0x0            0x02000504           {$12} // wr:1+1, rd:0; store.slm.d32.a32
        add (8|M0)               r108.0<1>:f   r108.0<1;1,0>:f   r7.0<1;1,0>:f    {Compacted}
(~f0.0) goto (8|M0)                          L16632                  L16632                
L16600:
        mov (8|M0)               r105.0<1>:d   r107.0<1;1,0>:d                 
(W)     jmpi                                 L16408                                
L16632:
        join (8|M0)                          L16944                                
L16648:
// sum of the weights: the 8 lanes added, SIMD4 then scalar (r5.0).
(W)     mov (8|M0)               r2.0<1>:ud    0x0:ud                              {$12.src}
        mov (8|M0)               r2.0<1>:ud    r108.0<1;1,0>:ud                 {F@1}
        cmp (8|M0)    (eq)f1.1   null<1>:w     r4.0<1;1,0>:w     0:w              
(W)     mov (4|M0)               r3.0<1>:ud    r2.4<1;1,0>:ud                   {I@2}
(W)     add (4|M0)               r6.0<1>:f     r2.0<1;1,0>:f     r3.0<1;1,0>:f    {I@1}
(W)     add (1|M0)               r6.4<1>:f     r6.0<0;1,0>:f     r6.2<0;1,0>:f    {F@1}
(W)     add (1|M0)               r6.5<1>:f     r6.1<0;1,0>:f     r6.3<0;1,0>:f   
(W)     add (1|M0)               r5.1<1>:f     r6.4<0;1,0>:f     r6.5<0;1,0>:f    {F@1}
// Lane 0: decay = exp2((peak - next) * log2 e); keep[subgroup] = decay; total = total * decay + sum; peak = next.
(~f1.1) goto (8|M0)                          L16944                  L16944                
L16792:
(W)     add (1|M0)               r2.0<1>:f     r11.0<0;1,0>:f    -r5.0<0;1,0>:f   {Compacted}
(W)     or (1|M0)                r7.0<1>:d     r80.2<0;1,0>:d    10304:w              
(W)     mul (1|M0)               r3.0<1>:f     r2.0<0;1,0>:f     1.442695e+00:f               {F@1}
(W)     or (1|M0)                r8.0<1>:d     r80.2<0;1,0>:d    10272:w              
        sync.nop                             null                             {Compacted,F@1}
(W)     math.exp (1|M0)          r6.0<1>:f     r3.0<0;1,0>:f                    {$3}
// send: SLM store keep[subgroup] = decay (0x2840).
(W)     send.slm (1|M0)          null     r7      r6:1    0x0            0x02008504           {A@2,$3} // wr:1+1, rd:0; store.slm.d32x1t.a32
// send: SLM load total[subgroup] (0x2820).
(W)     send.slm (1|M0)          r9       r8      null:0  0x0            0x02108500           {A@1,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mad (1|M0)               r10.0<1>:f    r5.1<0;0>:f       r6.0<0;0>:f       r9.0<0>:f        {Compacted,$4.dst}
// send: SLM store total[subgroup] = sum + decay * total.
(W)     send.slm (1|M0)          null     r8      r10:1   0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
// send: SLM store peak[subgroup] = next.
(W)     send.slm (1|M0)          null     r12     r5:1    0x0            0x02008504           {$11} // wr:1+1, rd:0; store.slm.d32x1t.a32
L16944:
        join (8|M0)                          L18368                                
L16960:
        sync.nop                             null                             {Compacted,$12.src}
// SLM fence and barrier: weights, keep, total and peak are visible.
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$15} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:ud    0x0:ud                              {$8.src}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$15.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$2} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r6.0<1>:ud    0x2840:uw                              {$3.src}
(W)     mov (1|M0)               r80.2<1>:d    0:w                              
// send: SLM block load of keep[0..7] (d32x8t); then acc[h] *= keep[h] for the 8 heads (both registers of each).
(W)     send.slm (1|M0)          r7       r6      null:0  0x0            0x0210C500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x8t.a32
        mul (8|M0)               r102.0<1>:f   r102.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted,$5.dst}
        mul (8|M0)               r101.0<1>:f   r101.0<1;1,0>:f   r7.0<0;1,0>:f    {Compacted}
        mul (8|M0)               r100.0<1>:f   r100.0<1;1,0>:f   r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r99.0<1>:f    r99.0<1;1,0>:f    r7.1<0;1,0>:f    {Compacted}
        mul (8|M0)               r98.0<1>:f    r98.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r97.0<1>:f    r97.0<1;1,0>:f    r7.2<0;1,0>:f    {Compacted}
        mul (8|M0)               r96.0<1>:f    r96.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r95.0<1>:f    r95.0<1;1,0>:f    r7.3<0;1,0>:f    {Compacted}
        mul (8|M0)               r94.0<1>:f    r94.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r93.0<1>:f    r93.0<1;1,0>:f    r7.4<0;1,0>:f    {Compacted}
        mul (8|M0)               r92.0<1>:f    r92.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r91.0<1>:f    r91.0<1;1,0>:f    r7.5<0;1,0>:f    {Compacted}
        mul (8|M0)               r90.0<1>:f    r90.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r89.0<1>:f    r89.0<1;1,0>:f    r7.6<0;1,0>:f    {Compacted}
        mul (8|M0)               r88.0<1>:f    r88.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
        mul (8|M0)               r87.0<1>:f    r87.0<1;1,0>:f    r7.7<0;1,0>:f    {Compacted}
// Value loop: i = 0 .. here - 1 (a do-while; here >= 1), work-item T owns channels 2T and 2T + 1: code byte T and scale byte
// T / 8 of value row cell[i]; acc[h] += coeff[i * 8 + h] * (e2m1(code), e2m1(code >> 4)) * e4m3(scale).
L17240:
(W)     shl (1|M0)               r2.0<1>:d     r80.2<0;1,0>:d    2:w               {Compacted,I@1}
        mov (8|M0)               r117.0<1>:d   r1.0<1;1,0>:uw                  
        sync.nop                             null                             {Compacted,$2.src}
(W)     add (1|M0)               r3.0<1>:d     r2.0<0;1,0>:d     10336:w               {I@2}
        sync.nop                             null                             {Compacted,$6.src}
        shr (8|M0)               r14.0<1>:ud   r84.0<1;1,0>:ud   3:w               {$5.src}
// send: SLM load cell[i].
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mul (1|M0)               acc0.0<1>:d   r6.0<0;1,0>:d     r80.2<0;1,0>:uw  {Compacted,$1.dst}
(W)     mach (1|M0)              r7.0<1>:d     r6.0<0;1,0>:d     r80.1<0;1,0>:d   {Compacted}
        sync.nop                             null                             {Compacted,$7.src}
(W)     addc (1|M0)              r8.0<1>:ud    r86.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@1}
        sync.nop                             null                             {Compacted,$14.src}
(W)     mov (1|M0)               r9.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$9.src}
        addc (8|M0)              r10.0<1>:ud   r8.0<0;1,0>:ud    r117.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r5.7<1>:ud    r9.0<0;1,0>:ud    r4.4<0;1,0>:ud   {I@2}
        mov (8|M0)               r11.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$10.src}
        addc (8|M0)              r3.0<1>:ud    r8.0<0;1,0>:ud    r14.0<1;1,0>:ud  {AccWrEn,Compacted}
        add (8|M0)               r12.1<2>:ud   r11.0<1;1,0>:ud   r5.7<0;1,0>:ud   {I@2}
        mov (8|M0)               r12.0<2>:d    r10.0<1;1,0>:d                  
        add (8|M0)               r6.0<1>:ud    acc0.0<1;1,0>:ud  r5.7<0;1,0>:ud  
// send: load the code byte value_rows[cell[i] * stride + tid] (d8u32).
        send.ugm (8|M0)          r2       r12     null:0  0x0            0x04100980           {A@2,$9} // wr:2+0, rd:1; load.ugm.d8u32.a64
        addc (8|M0)              r7.0<1>:ud    r3.0<1;1,0>:ud    0x80:ud              {AccWrEn,Compacted,A@1}
(W)     mov (1|M0)               r8.0<1>:hf    -qnan(0x1FF):hf                             
        mov (8|M0)               r15.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     shl (1|M0)               r5.7<1>:d     r80.2<0;1,0>:d    5:w              
        add (8|M0)               r16.1<2>:ud   r15.0<1;1,0>:ud   r6.0<1;1,0>:ud   {Compacted,I@2}
        mov (8|M0)               r16.0<2>:d    r7.0<1;1,0>:d                   
(W)     add (1|M0)               r6.0<1>:d     r5.7<0;1,0>:d     8192:w               {I@3}
// send: load the scale byte value_rows[... + 128 + tid / 8] (d8u32).
        send.ugm (8|M0)          r9       r16     null:0  0x0            0x04100980           {A@2,$14} // wr:2+0, rd:1; load.ugm.d8u32.a64
(W)     add (1|M0)               r80.2<1>:d    r80.2<0;1,0>:d    1:w              
        mov (8|M0)               r18.0<1>:d    r2.0<4;1,0>:ub                   {$9.dst}
        and (8|M0)               r11.0<2>:b    r2.0<4;1,0>:b     7:w              
        shr (8|M0)               r19.0<1>:ud   r18.0<1;1,0>:ud   4:w               {I@2}
        cmp (8|M0)    (gt)f1.0   null<1>:uw    r11.0<2;1,0>:ub   0x1:uw              {I@2}
        and (8|M0)    (eq)f0.0   r10.0<1>:d    r19.0<1;1,0>:d    7:w               {Compacted,I@2}
        mov (8|M0)    (eq)f0.1   r14.0<1>:d    r11.0<2;1,0>:ub                 
        shl (8|M0)               r7.0<1>:d     r18.0<1;1,0>:d    28:w               {Compacted}
(f1.0)  sel (8|M0)               r20.0<1>:d    r8.0<0;1,0>:w     0:w               {F@1}
        cmp (8|M0)    (gt)f1.1   r12.0<1>:ud   r10.0<1;1,0>:ud   0x1:uw              {I@4}
        mov (8|M0)               r3.0<1>:d     r9.0<4;1,0>:ub                   {$14.dst}
        add3 (8|M0)              acc0.0<1>:d   r14.0<1;0>:d      -r20.0<1;0>:d     0:w               {I@3}
        cmp (8|M0)    (eq)f1.0   null<1>:w     r9.0<4;1,0>:b     127:w              
        add3 (8|M0)              acc2.0<1>:d   r10.0<1;0>:d      -r12.0<1;0>:d     0:w               {I@4}
        cmp (8|M0)    (gt)f1.1   null<1>:uw    r9.0<4;1,0>:ub    0x7:uw             
        shl (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     20:w               {Compacted,I@5}
        shl (8|M0)               r13.0<1>:d    acc0.0<1;1,0>:d   22:w              
        shl (8|M0)               r21.0<1>:d    acc2.0<1;1,0>:d   22:w              
// send: SLM block load of coeff[i * 8 .. i * 8 + 7] (d32x8t, the 8 heads' weights for key i).
(W)     send.slm (1|M0)          r8       r6      null:0  0x0            0x0210C500           {$0} // wr:1+0, rd:1; load.slm.d32x8t.a32
        shl (8|M0)               r19.0<1>:d    r19.0<1;1,0>:d    28:w               {Compacted}
        mov (8|M0)               r2.0<1>:f     r9.0<4;1,0>:ub                   {Compacted}
        add (8|M0)               r3.0<1>:d     r3.0<1;1,0>:d     1006632960:d               {I@4}
        add (8|M0)               r13.0<1>:d    r13.0<1;1,0>:d    1052770304:d               {I@4}
        add (8|M0)               r21.0<1>:d    r21.0<1;1,0>:d    1052770304:d               {I@4}
(f0.1)  mov (8|M0)               r13.0<1>:d    0:w                              
(f0.0)  mov (8|M0)               r21.0<1>:d    0:w                              
        mul (8|M0)               r2.0<1>:f     r2.0<1;1,0>:f     1.953125e-03:f               {Compacted,F@1}
        bfn.0xF8 (8|M0)          r10.0<1>:ud   r7.0<1;0>:ud      r4.5<0;0>:ud      r13.0<1>:ud      {I@2} // s0&s1|s2
(W)     cmp (8|M0)    (lt)f0.0   null<1>:ud    r80.2<0;1,0>:ud   r4.6<0;1,0>:ud  
(f1.1)  mov (8|M0)               r2.0<1>:f     r3.0<1;1,0>:f                   
        bfn.0xF8 (8|M0)          r21.0<1>:ud   r19.0<1;0>:ud     r4.5<0;0>:ud      r21.0<1>:ud      {I@3} // s0&s1|s2
(f1.0)  mov (8|M0)               r2.0<1>:f     qnan(0x3FFFFF):f                              
        mul (8|M0)               acc0.0<1>:f   r2.0<1;1,0>:f     r10.0<1;1,0>:f   {Compacted,A@1}
        mul (8|M0)               acc1.0<1>:f   r2.0<1;1,0>:f     r21.0<1;1,0>:f   {Compacted,I@1}
        mad (8|M0)               r102.0<1>:f   r102.0<1;0>:f     acc0.0<1;0>:f     r8.0<0>:f        {Compacted,$0.dst}
        mad (8|M0)               r100.0<1>:f   r100.0<1;0>:f     acc0.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r98.0<1>:f    r98.0<1;0>:f      acc0.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r96.0<1>:f    r96.0<1;0>:f      acc0.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r94.0<1>:f    r94.0<1;0>:f      acc0.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r92.0<1>:f    r92.0<1;0>:f      acc0.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r90.0<1>:f    r90.0<1;0>:f      acc0.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r88.0<1>:f    r88.0<1;0>:f      acc0.0<1;0>:f     r8.7<0>:f        {Compacted}
        mad (8|M0)               r101.0<1>:f   r101.0<1;0>:f     acc1.0<1;0>:f     r8.0<0>:f        {Compacted}
        mad (8|M0)               r99.0<1>:f    r99.0<1;0>:f      acc1.0<1;0>:f     r8.1<0>:f        {Compacted}
        mad (8|M0)               r97.0<1>:f    r97.0<1;0>:f      acc1.0<1;0>:f     r8.2<0>:f        {Compacted}
        mad (8|M0)               r95.0<1>:f    r95.0<1;0>:f      acc1.0<1;0>:f     r8.3<0>:f        {Compacted}
        mad (8|M0)               r93.0<1>:f    r93.0<1;0>:f      acc1.0<1;0>:f     r8.4<0>:f        {Compacted}
        mad (8|M0)               r91.0<1>:f    r91.0<1;0>:f      acc1.0<1;0>:f     r8.5<0>:f        {Compacted}
        mad (8|M0)               r89.0<1>:f    r89.0<1;0>:f      acc1.0<1;0>:f     r8.6<0>:f        {Compacted}
        mad (8|M0)               r87.0<1>:f    r87.0<1;0>:f      acc1.0<1;0>:f     r8.7<0>:f        {Compacted}
// i += 1; loop while i < here (the weighted values accumulate with a mad per head and channel).
(f0.0)  goto.b (8|M0)                        L18224                  L17240                
L18224:
        join (8|M0)                          L18368                                
L18240:
// SLM fence and barrier: nobody still reads coeff or cell when the next chunk overwrites them.
(W)     send.slm (1|M0)          r2       r78     null:0  0x0            0x0210001F           {$12} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r78.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$12.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$13} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     add (1|M0)               r83.0<1>:d    r83.0<0;1,0>:d    1:w               {Compacted}
// chunk += 1 (r83.0); loop while chunk < end (back to 222).
(W)     cmp (8|M0)    (lt)f1.0   null<1>:ud    r83.0<0;1,0>:ud   r79.4<0;1,0>:ud  {I@1}
(f1.0)  goto.b (8|M0)                        L18368                  L2736                
L18368:
        join (8|M0)                          L22176                                
// Final stores, per head h = 0..7 (unrolled): partials[base + tid * 2 .. + 1] = acc[h] with base = ((kv * 8 + h) * runs +
// segment) * 258, and work-item h also stores peak[h] and total[h] at base + 256, 257.
L18384:
(W)     shl (1|M0)               r79.2<1>:d    r79.2<0;1,0>:d    3:w              
        shl (8|M0)               r120.0<1>:d   r117.0<1;1,0>:d   3:w               {Compacted}
(W)     mul (1|M0)               acc0.0<1>:d   r79.2<0;1,0>:d    r5.10<0;1,0>:uw  {I@2}
        sync.nop                             null                             {Compacted,$3.src}
(W)     mach (1|M0)              r6.0<1>:d     r79.2<0;1,0>:d    r5.5<0;1,0>:d    {$8.src}
        shr (8|M0)               r119.0<1>:ud  r117.0<1;1,0>:ud  29:w              
        sync.nop                             null                             {Compacted,$11.src}
(W)     add (1|M0)               r5.7<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@2}
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     0:w              
(W)     mul (1|M0)               r79.4<1>:d    r5.7<0;1,0>:d     258:w               {I@2}
        sync.allrd                           ($1,$2,$5,$7,$12,$15)                
        mov (8|M0)               r2.0<1>:f     r102.0<1;1,0>:f                  {Compacted,$4.src}
(W)     shl (1|M0)               r7.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.0<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.allrd                           ($9,$14)                
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r7.0<0;1,0>:ud   {AccWrEn,I@2}
        sync.nop                             null                             {Compacted,$13.src}
        mov (8|M0)               r3.0<1>:f     r101.0<1;1,0>:f                  {Compacted,$0.src}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.0<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        sync.nop                             null                             {Compacted,$6.src}
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[0] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L18928                  L18928                
L18752:
(W)     mov (1|M0)               r3.0<1>:ud    0x2820:uw                              {$3.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2800:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[0], total[0] (d32x2, the work-item with tid == 0; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L18928:
        join (8|M0)                          L22176                                
L18944:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    1:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     1:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r100.0<1;1,0>:f                  {Compacted,$3.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r99.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[1] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L19392                  L19392                
L19216:
(W)     mov (1|M0)               r3.0<1>:ud    0x2824:uw                              {$7.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2804:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[1], total[1] (d32x2, the work-item with tid == 1; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19392:
        join (8|M0)                          L22176                                
L19408:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    2:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     2:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r98.0<1;1,0>:f                   {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r97.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[2] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$11} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L19856                  L19856                
L19680:
(W)     mov (1|M0)               r3.0<1>:ud    0x2828:uw                              {$11.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2808:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[2], total[2] (d32x2, the work-item with tid == 2; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L19856:
        join (8|M0)                          L22176                                
L19872:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    3:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     3:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r96.0<1;1,0>:f                   {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r95.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[3] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$15} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L20320                  L20320                
L20144:
(W)     mov (1|M0)               r3.0<1>:ud    0x282C:uw                              {$15.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x280C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[3], total[3] (d32x2, the work-item with tid == 3; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20320:
        join (8|M0)                          L22176                                
L20336:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    4:w              
        cmp (8|M0)    (eq)f0.1   null<1>:w     r1.0<1;1,0>:w     4:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r94.0<1;1,0>:f                   {Compacted,$15.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r93.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$2.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[4] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$3} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.1) goto (8|M0)                          L20784                  L20784                
L20608:
(W)     mov (1|M0)               r3.0<1>:ud    0x2830:uw                              {$3.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$4} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2810:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$5} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$5.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$4.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[4], total[4] (d32x2, the work-item with tid == 4; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L20784:
        join (8|M0)                          L22176                                
L20800:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    5:w              
        cmp (8|M0)    (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     5:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r92.0<1;1,0>:f                   {Compacted,$3.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r91.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$6.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[5] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$7} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f0.0) goto (8|M0)                          L21248                  L21248                
L21072:
(W)     mov (1|M0)               r3.0<1>:ud    0x2834:uw                              {$7.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$8} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2814:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$9} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$9.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$8.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[5], total[5] (d32x2, the work-item with tid == 5; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$10} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L21248:
        join (8|M0)                          L22176                                
L21264:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    6:w              
        cmp (8|M0)    (eq)f1.1   null<1>:w     r1.0<1;1,0>:w     6:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r90.0<1;1,0>:f                   {Compacted,$7.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r89.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.4<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.4<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.4<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$10.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[6] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$11} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.1) goto (8|M0)                          L21712                  L21712                
L21536:
(W)     mov (1|M0)               r3.0<1>:ud    0x2838:uw                              {$11.src}
(W)     add (1|M0)               r2.0<1>:d     r79.4<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$12} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x2818:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$13} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$13.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$12.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[6], total[6] (d32x2, the work-item with tid == 6; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$14} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L21712:
        join (8|M0)                          L22176                                
L21728:
(W)     add (1|M0)               r5.7<1>:d     r79.2<0;1,0>:d    7:w              
        cmp (8|M0)    (eq)f1.0   null<1>:w     r1.0<1;1,0>:w     7:w              
(W)     mul (1|M0)               acc0.0<1>:d   r5.7<0;1,0>:d     r5.10<0;1,0>:uw  {I@2}
(W)     mach (1|M0)              r6.0<1>:d     r5.7<0;1,0>:d     r5.5<0;1,0>:d   
        mov (8|M0)               r2.0<1>:f     r88.0<1;1,0>:f                   {Compacted,$11.src}
(W)     add (1|M0)               r7.0<1>:d     r6.0<0;1,0>:d     r79.0<0;1,0>:d   {Compacted,I@1}
        mov (8|M0)               r3.0<1>:f     r87.0<1;1,0>:f                   {Compacted}
(W)     mul (1|M0)               r79.0<1>:d    r7.0<0;1,0>:d     258:w               {Compacted,I@1}
(W)     shl (1|M0)               r8.0<1>:d     r79.0<0;1,0>:d    2:w               {Compacted,I@1}
(W)     shr (1|M0)               r8.1<1>:ud    r79.0<0;1,0>:ud   30:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     addc (1|M0)              r9.0<1>:ud    r80.0<0;1,0>:ud   r8.0<0;1,0>:ud   {AccWrEn,I@2}
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r11.0<1>:ud   r9.0<0;1,0>:ud    r120.0<1;1,0>:ud {AccWrEn,Compacted,I@2}
(W)     add3 (1|M0)              r9.1<1>:ud    r10.0<0;0>:ud     r79.3<0;0>:ud     r8.1<0>:ud       {I@2}
        mov (8|M0)               acc0.0<1>:ud  acc0.0<1;1,0>:ud                
        add3 (8|M0)              r12.0<1>:ud   acc0.0<1;0>:ud    r9.1<0;0>:ud      r119.0<1>:ud     {I@2}
        mov (8|M0)               r16.1<2>:ud   r12.0<1;1,0>:ud                  {I@1}
        mov (8|M0)               r16.0<2>:d    r11.0<1;1,0>:d                  
// send: store acc[7] (d32x2 per work-item, a64) at partials[base + tid * 2].
        send.ugm (8|M0)          null     r16     r2:2    0x0            0x04001584           {A@1,$15} // wr:2+2, rd:0; store.ugm.d32x2.a64
(~f1.0) goto (8|M0)                          L22176                  L22176                
L22000:
(W)     mov (1|M0)               r3.0<1>:ud    0x283C:uw                              {$15.src}
(W)     add (1|M0)               r2.0<1>:d     r79.0<0;1,0>:d    256:w               {Compacted}
(W)     send.slm (1|M0)          r6       r3      null:0  0x0            0x02108500           {A@2,$0} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    0x281C:uw                             
(W)     shl (1|M0)               r2.1<1>:d     r2.0<0;1,0>:d     2:w               {Compacted,I@2}
(W)     send.slm (1|M0)          r9       r7      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     addc (1|M0)              r8.0<1>:ud    r80.0<0;1,0>:ud   r2.1<0;1,0>:ud   {AccWrEn,I@1}
(W)     shr (1|M0)               r5.7<1>:ud    r2.0<0;1,0>:ud    30:w              
(W)     mov (1|M0)               r10.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (1|M0)               r12.0<2>:f    r8.0<0;1,0>:f                    {Compacted,I@3}
        sync.nop                             null                             {Compacted,$1.dst}
(W)     mov (1|M0)               r9.1<1>:f     r6.0<0;1,0>:f                    {Compacted,$0.dst}
(W)     add3 (1|M0)              r12.1<2>:ud   r10.0<0;0>:ud     r79.3<0;0>:ud     r5.7<0>:ud       {I@1}
// send: store peak[7], total[7] (d32x2, the work-item with tid == 7; both read from SLM just before).
(W)     send.ugm (1|M0)          null     r12     r9:1    0x0            0x02009584           {A@1,$2} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L22176:
        join (8|M0)                          L22192                                
L22192:
(W)     mov (8|M0)               r127.0<1>:f   r78.0<1;1,0>:f                   {Compacted}
// send: end of thread (EOT).
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L22216:
(W)     mov (16|M0)              null<1>:ud    0xDF102CE1:ud                             
(W)     mov (16|M0)              null<1>:ud    0x7562E9A9:ud                             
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
