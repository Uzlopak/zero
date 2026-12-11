// add: c[i] = a[i] + b[i], SIMD8, one float per lane. Baseline from `ocloc compile -device arl-h` (see shaders/common/add.cl);
// from here on this file is hand-kept. Tokens: {$n} send scoreboard (dst/src waits), {I@n}/{F@n}/{A@n} distance to the
// producing integer/float/any-pipe instruction.
//
// Registers (field meanings inferred from how the instructions use them; payload layout from .ze_info):
//   on entry  r0 thread header (r0.0 payload base address, r0.1 group id x, r0.4 thread index in the group);
//             r1 inline payload, bytes 0-31 (r1.0 global id offset x, r1.3 local size x)
//   r4        copy of the inline payload, taken before r1 is reused by the block read below
//   r5, r6    cross-thread payload, bytes 32-95: r5.4/r5.5/r5.6 byte offsets of a/b/c within their buffers;
//             r5.7/r6.0/r6.1 their bindless surface-state offsets
//   r1..r3    per-thread payload after the block reads: local ids (r1.0 holds eight uw lanes, local id x)

// Prologue (compiler boilerplate): read the per-thread and cross-thread payload with block reads.
// r127 is the message header: r127.2 = block address, r127.0.uw = thread index (96 bytes of per-thread data each).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
// Save the inline payload from r1 into r4 (the first block read overwrites r1).
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud                  
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0} // wr:1h+0, rd:2; oword aligned block read x4
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1} // wr:1h+0, rd:1; oword aligned block read x2
        nop                    
        nop                    
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4

// Global id x = group id x * local size x + local id x + global offset x (mul/mach build the 64-bit product in acc0).
(W)     mov (8|M0)               r2.0<1>:ud    r0.0<1;1,0>:ud                   {$0.dst}
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mul (1|M0)               acc0.0<1>:ud  r4.3<0;1,0>:ud    r2.2<0;1,0>:uw   {A@1}
(W)     mach (1|M0)              r8.0<1>:ud    r4.3<0;1,0>:ud    r2.1<0;1,0>:ud   {AccWrEn}
        mov (8|M0)               r3.0<1>:d     r1.0<1;1,0>:uw                   {$1.dst}
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.nop                             null                             {Compacted,$2.dst}
// a0.0 selects the bindless surface state of argument a (r5.7) for the load below.
(W)     mov (1|M0)               a0.0<1>:ud    r5.7<0;1,0>:d                    {A@1}
        addc (8|M0)              r9.0<1>:ud    r7.0<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn,Compacted,I@2}
(W)     mov (8|M0)               r127.0<1>:f   r2.0<1;1,0>:f                    {Compacted}
        add (8|M0)               acc2.0<1>:d   r9.0<1;1,0>:d     r4.0<0;1,0>:d    {I@1}
        add (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud  r8.0<0;1,0>:ud  

// r11 = gid * 4: byte offset of this lane's float; r12/r14/r11 = buffer offset + r11 for a, b and c.
        shl (8|M0)               r11.0<1>:d    acc2.0<1;1,0>:d   2:w              
        add (8|M0)               r12.0<1>:d    r5.4<0;1,0>:d     r11.0<1;1,0>:d   {Compacted,I@1}
        add (8|M0)               r14.0<1>:d    r5.5<0;1,0>:d     r11.0<1;1,0>:d   {Compacted}
// load a[gid] into r13 (a0.0 = a's surface state)
        send.ugm (8|M0)          r13      r12     null:0  a0.0        0x22100500           {ExBSO,A@2,$3} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// switch a0.0 to b's surface state (r6.0)
(W)     mov (1|M0)               a0.0<1>:ud    r6.0<0;1,0>:d                    {A@1}
        add (8|M0)               r11.0<1>:d    r5.6<0;1,0>:d     r11.0<1;1,0>:d   {Compacted}
// load b[gid] into r15
        send.ugm (8|M0)          r15      r14     null:0  a0.0        0x22100500           {ExBSO,A@3,$4} // wr:1+0, rd:1; load.ugm.d32.a32.bss[a0.0]
// switch a0.0 to c's surface state (r6.1)
(W)     mov (1|M0)               a0.0<1>:ud    r6.1<0;1,0>:d                    {A@1}
        sync.nop                             null                             {Compacted,$4.dst}
// the kernel's arithmetic: r16 = a + b (waits for load a, $3, and load b, $4)
        add (8|M0)               r16.0<1>:f    r13.0<1;1,0>:f    r15.0<1;1,0>:f   {Compacted,$3.dst}
// store r16 to c[gid]
        send.ugm (8|M0)          null     r11     r16:1   a0.0        0x22000504           {ExBSO,A@1,$5} // wr:1+1, rd:0; store.ugm.d32.a32.bss[a0.0]
// end of thread
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT} // wr:1+0, rd:0; end of thread
// Trailer after the thread ends: compiler marker words and illegal-instruction padding.
L568:
(W)     mov (16|M0)              null<1>:ud    0x8A2043B5:ud                             
(W)     mov (16|M0)              null<1>:ud    0x2E57594F:ud                             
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
