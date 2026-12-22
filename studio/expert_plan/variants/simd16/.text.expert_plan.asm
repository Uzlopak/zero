// As ocloc compiled it with intel_reqd_sub_group_size(16) in place of 8: the same instructions on 16 logical lanes, 16 subgroups for the 256-thread group. Not hand-edited.
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                             
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud             
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw             
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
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
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2} // wr:1h+0, rd:2; oword aligned block read x4
(W)     mov (8|M0)               r33.0<1>:ud   r0.0<1;1,0>:ud                  
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
        sync.nop                             null                             {Compacted,A@1}
        sync.nop                             null                             {Compacted,$0.dst}
        mov (16|M0)              r34.0<1>:d    r1.0<1;1,0>:uw                   {A@1}
        sync.nop                             null                             {Compacted,$2.dst}
        cmp (16|M0)   (le)f0.0   null<1>:d     r5.7<0;1,0>:ud    r34.0<1;1,0>:ud  {I@1}
(~f0.0) goto (16|M0)                         L392                  L392                
L360:
        mov (16|M0)              r36.0<1>:d    0:w                              
        goto (16|M0)                         L392                  L536                
L392:
        join (16|M0)                         L536                                
L408:
        shl (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    2:w               {Compacted,$1.dst}
        addc (8|M0)              r8.0<1>:ud    r4.2<0;1,0>:ud    r2.0<1;1,0>:ud   {AccWrEn,Compacted,I@1}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r4.2<0;1,0>:ud    r3.0<1;1,0>:ud   {AccWrEn}
        add (8|M0)               r11.1<2>:ud   r10.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r13.1<2>:ud   r16.0<1;1,0>:ud   r4.3<0;1,0>:ud   {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (16|M0)         r36      r11     null:0  0x0            0x08200580           {A@1,$3} // wr:4+0, rd:2; load.ugm.d32.a64
L536:
        join (16|M0)                         L552                                
L552:
        cmp (16|M0)   (eq)f1.1   null<1>:d     r36.0<1;1,0>:d    -1:w               {$3.dst}
        cmp (16|M0)   (gt)f1.0   null<1>:d     r5.5<0;1,0>:ud    r34.0<1;1,0>:ud 
        cmp (16|M0)   (eq)f0.1   null<1>:d     r36.0<1;1,0>:d    -1:w              
(~f1.1) cmp (16|M0)   (le)f1.1   null<1>:d     r5.7<0;1,0>:ud    r34.0<1;1,0>:ud 
(f1.0)  cmp (16|M0)   (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w              
        shl (16|M0)              r40.0<1>:d    r34.0<1;1,0>:d    2:w               {Compacted}
        mov (16|M0)              r2.0<1>:d     0:w                               {$1.dst}
        send.slm (16|M0)         null     r40     r2:2    0x0            0x04000504           {A@1,$4} // wr:2+2, rd:0; store.slm.d32.a32
(~f0.1) cmp (16|M0)   (le)f0.1   null<1>:d     r5.7<0;1,0>:ud    r34.0<1;1,0>:ud 
(~f1.1) sel (16|M0)              r38.0<1>:d    r36.0<1;1,0>:d    0:w              
(f1.0)  goto (16|M0)                         L752                  L752                
L720:
        mov (16|M0)              r42.0<1>:d    0:w                              
        goto (16|M0)                         L752                  L888                
L752:
        join (16|M0)                         L888                                
L768:
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r40.0<1;1,0>:ud  {AccWrEn,Compacted,$4.src}
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r3.0<1>:ud    r4.0<0;1,0>:ud    r41.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r9.1<2>:ud    r8.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r9.0<2>:d     r2.0<1;1,0>:d                   
        add (8|M8)               r11.1<2>:ud   r14.0<1;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r11.0<2>:d    r3.0<1;1,0>:d                   
        send.ugm (16|M0)         r42      r9      null:0  0x0            0x08200580           {A@1,$5} // wr:4+0, rd:2; load.ugm.d32.a64
L888:
        join (16|M0)                         L904                                
L904:
        cmp (16|M0)   (eq)f0.0   null<1>:w     r1.0<1;1,0>:w     0:w              
        add (16|M0)              r44.0<1>:d    r40.0<1;1,0>:d    268436480:d              
        add (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    3072:w               {$4.src}
        mov (16|M0)              r8.0<1>:d     0:w                               {$5.src}
        send.slm (16|M0)         null     r44     r42:2   0x0            0x04000504           {A@3,$5} // wr:2+2, rd:0; store.slm.d32.a32
        send.slm (16|M0)         null     r2      r8:2    0x0            0x04000504           {A@1,$6} // wr:2+2, rd:0; store.slm.d32.a32
(~f0.0) goto (16|M0)                         L1064                  L1064                
L1016:
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {$6.src}
(W)     mov (1|M0)               r3.0<1>:d     0:w                              
(W)     send.slm (1|M0)          null     r2      r3:1    0x0            0x02008504           {A@1,$7} // wr:1+1, rd:0; store.slm.d32x1t.a32
L1064:
        join (16|M0)                         L1080                                
L1080:
        sync.allrd                           ($6,$7)                
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r3.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$9} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (eq)f1.1   null<1>:d     r38.0<1;1,0>:d    0:w              
        cmp (16|M0)   (eq)f1.0   null<1>:d     r38.0<1;1,0>:d    0:w              
(W)     mov (1|M0)               r47.1<1>:uw   f1.0<0;1,0>:uw                   {Compacted}
(f1.1)  goto (16|M0)                         L1280                  L1280                
L1240:
        shl (16|M0)              r8.0<1>:d     r38.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted,$9.src}
        add (16|M0)              r8.0<1>:d     r8.0<1;1,0>:d     -4:w               {Compacted,I@2}
        send.slm (16|M0)         null     r8      r2:2    0x0            0x04000504           {A@1,$10} // wr:2+2, rd:0; store.slm.d32.a32
L1280:
        join (16|M0)                         L1296                                
L1296:
        cmp (16|M0)   (gt)f1.1   null<1>:d     r5.6<0;1,0>:ud    r34.0<1;1,0>:ud 
(W)     not (1|M0)               f1.0<1>:uw    f1.1<0;1,0>:uw                   {Compacted}
(~f1.0) cmp (16|M0)   (eq)f1.0   null<1>:d     r6.0<0;1,0>:d     0:w              
(f1.0)  goto (16|M0)                         L3120                  L3120                
L1352:
(W)     cmp (16|M0)   (lt)f1.0   null<1>:d     r6.0<0;1,0>:ud    0x4:uw             
(W)     and (1|M0)               r46.0<1>:d    r6.0<0;1,0>:d     3:w               {Compacted}
(~f1.0) goto (16|M0)                         L1424                  L1424                
L1392:
(W)     mov (1|M0)               r74.4<1>:d    0:w                              
        goto (16|M0)                         L1424                  L2696                
L1424:
        join (16|M0)                         L2696                                
L1440:
(W)     and (1|M0)               r46.1<1>:d    r6.0<0;1,0>:d     -4:w               {Compacted}
(W)     mov (1|M0)               r46.2<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r46.3<1>:d    r4.1<0;1,0>:d                   
(W)     mov (2|M0)               r74.4<1>:d    0:w                              
L1496:
(W)     shl (1|M0)               r46.4<1>:d    r74.4<0;1,0>:d    1:w               {I@1}
(W)     mul (1|M0)               acc0.0<1>:d   r46.4<0;1,0>:d    r5.12<0;1,0>:uw  {I@1}
        sync.nop                             null                             {Compacted,$11.src}
(W)     mach (1|M0)              r2.0<1>:d     r46.4<0;1,0>:d    r5.6<0;1,0>:d    {$10.src}
        add (16|M0)              r8.0<1>:d     r2.0<0;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r48      r15     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r48.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$12.dst}
(~f1.1) goto (16|M0)                         L1776                  L1776                
L1736:
        shl (16|M0)              r2.0<1>:d     r48.0<1;1,0>:d    2:w               {Compacted,$9.src}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (16|M0)         null     r2      null:0  0x0            0x04000508           {A@1,$13} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L1776:
        join (16|M0)                         L2648                                
L1792:
(W)     or (1|M0)                r2.0<1>:d     r46.4<0;1,0>:d    2:w               {Compacted,$13.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r50      r15     null:0  0x0            0x08200580           {A@1,$14} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r50.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$14.dst}
(~f1.0) goto (16|M0)                         L2040                  L2040                
L2000:
        shl (16|M0)              r2.0<1>:d     r50.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (16|M0)         null     r2      null:0  0x0            0x04000508           {A@1,$15} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L2040:
        join (16|M0)                         L2648                                
L2056:
(W)     or (1|M0)                r2.0<1>:d     r46.4<0;1,0>:d    4:w               {Compacted,$15.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r52      r15     null:0  0x0            0x08200580           {A@1,$0} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r52.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$0.dst}
(~f1.1) goto (16|M0)                         L2304                  L2304                
L2264:
        shl (16|M0)              r2.0<1>:d     r52.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (16|M0)         null     r2      null:0  0x0            0x04000508           {A@1,$1} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L2304:
        join (16|M0)                         L2648                                
L2320:
(W)     or (1|M0)                r2.0<1>:d     r46.4<0;1,0>:d    6:w               {Compacted,$1.src}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted}
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r46.2<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r46.3<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r54      r15     null:0  0x0            0x08200580           {A@1,$2} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.0   null<1>:d     r54.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$2.dst}
(~f1.0) goto (16|M0)                         L2568                  L2568                
L2528:
        shl (16|M0)              r2.0<1>:d     r54.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (16|M0)         null     r2      null:0  0x0            0x04000508           {A@1,$11} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L2568:
        join (16|M0)                         L2648                                
L2584:
(W)     add (1|M0)               r74.5<1>:d    r74.5<0;1,0>:d    4:w              
(W)     add (1|M0)               r74.4<1>:d    r74.4<0;1,0>:d    4:w              
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r74.5<0;1,0>:d    r46.1<0;1,0>:d   {I@2}
(~f1.1) goto.b (16|M0)                       L2648                  L1496                
L2648:
        join (16|M0)                         L2696                                
L2664:
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r46.0<0;1,0>:d    0:w              
(f1.0)  goto (16|M0)                         L2696                  L3120                
L2696:
        join (16|M0)                         L3120                                
L2712:
(W)     mov (1|M0)               r46.5<1>:d    r4.0<0;1,0>:d                   
(W)     mov (1|M0)               r46.6<1>:d    r4.1<0;1,0>:d                   
(W)     mov (1|M0)               r46.7<1>:d    0:w                              
L2760:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)                
(W)     shl (1|M0)               r2.0<1>:d     r74.4<0;1,0>:d    1:w               {Compacted,I@7}
(W)     mul (1|M0)               acc0.0<1>:d   r2.0<0;1,0>:d     r5.12<0;1,0>:uw  {Compacted,I@1}
(W)     mach (1|M0)              r3.0<1>:d     r2.0<0;1,0>:d     r5.6<0;1,0>:d    {Compacted,$9.src}
        add (16|M0)              r8.0<1>:d     r3.0<0;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@1}
        shl (16|M0)              r10.0<1>:d    r8.0<1;1,0>:d     2:w               {Compacted,I@1}
        addc (8|M0)              r12.0<1>:ud   r10.0<1;1,0>:ud   r46.5<0;1,0>:ud  {AccWrEn,Compacted,I@1}
        shr (16|M0)              r8.0<1>:ud    r8.0<1;1,0>:ud    30:w              
        mov (8|M0)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r13.0<1>:ud   r11.0<1;1,0>:ud   r46.5<0;1,0>:ud  {AccWrEn}
        add3 (8|M0)              r15.1<2>:ud   r14.0<1;0>:ud     r8.0<1;0>:ud      r46.6<0>:ud      {I@2}
        mov (8|M8)               r20.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r15.0<2>:d    r12.0<1;1,0>:d                  
        add3 (8|M8)              r17.1<2>:ud   r20.0<1;0>:ud     r9.0<1;0>:ud      r46.6<0>:ud      {I@2}
        mov (8|M8)               r17.0<2>:d    r13.0<1;1,0>:d                  
        send.ugm (16|M0)         r56      r15     null:0  0x0            0x08200580           {A@1,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        cmp (16|M0)   (lt)f1.1   null<1>:d     r56.0<1;1,0>:ud   r5.5<0;1,0>:ud   {$4.dst}
(~f1.1) goto (16|M0)                         L3024                  L3024                
L2984:
        shl (16|M0)              r2.0<1>:d     r56.0<1;1,0>:d    2:w               {Compacted}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436480:d               {I@1}
        send.slm (16|M0)         null     r2      null:0  0x0            0x04000508           {A@1,$3} // wr:2+0, rd:0; atomic_iinc.slm.d32.a32
L3024:
        join (16|M0)                         L3120                                
L3040:
(W)     add (1|M0)               r46.7<1>:d    r46.7<0;1,0>:d    1:w              
(W)     cmp (16|M0)   (eq)f1.0   null<1>:d     r46.7<0;1,0>:d    r46.0<0;1,0>:d   {I@1}
(f1.0)  goto (16|M0)                         L3120                  L3120                
L3088:
(W)     add (1|M0)               r74.4<1>:d    r74.4<0;1,0>:d    1:w              
(W)     jmpi                                 L2760                                
L3120:
        join (16|M0)                         L3136                                
L3136:
        sync.allrd                           ($1,$3,$10,$11,$13,$15)                
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$6} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$9.src}
(W)     mov (2|M0)               r3.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$6.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$7} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        send.slm (16|M0)         r60      r40     null:0  0x0            0x04200500           {$8} // wr:2+0, rd:2; load.slm.d32.a32
        send.slm (16|M0)         r58      r44     null:0  0x0            0x04200500           {$9} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (ne)f1.0   null<1>:d     r60.0<1;1,0>:d    0:w               {$8.dst}
(~f1.0) cmp (16|M0)   (eq)f1.0   null<1>:d     r58.0<1;1,0>:d    0:w               {$9.dst}
(f1.0)  goto (16|M0)                         L3432                  L3432                
L3320:
(W)     mov (1|M0)               f1.1<1>:uw    0x0:uw                             
        cmp (16|M0)   (eq)f1.1   null<1>:w     r47.0<0;1,0>:uw   r47.0<0;1,0>:uw 
(W)     mov (1|M0)               r3.0<1>:f     0x10001400:f                               {$7.src}
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                               {I@6}
(W)     cbit (1|M0)              r3.1<1>:ud    f1.1<0;1,0>:uw                  
(W)     mov (1|M0)               r7.0<1>:d     r3.1<0;1,0>:ud                   {I@1}
(W)     send.slm (1|M0)          null     r3      r7:1    0x0            0x0200050C           {A@1,$10} // wr:1+1, rd:0; atomic_iadd.slm.d32.a32
L3432:
        join (16|M0)                         L3448                                
L3448:
(W)     mov (1|M0)               f1.1<1>:uw    r47.1<0;1,0>:uw                 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f0.1)  sel (16|M0)              acc0.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw              {A@1}
(f1.1)  sel (16|M0)              acc2.0<1>:uw  r2.0<0;1,0>:uw    0x0:uw             
        or (16|M0)    (ne)f1.1   null<1>:uw    acc0.0<1;1,0>:uw  acc2.0<1;1,0>:uw
(f1.1)  goto (16|M0)                         L3848                  L3848                
L3544:
        sync.nop                             null                             {Compacted,$10.src}
        shl (16|M0)              r2.0<1>:d     r36.0<1;1,0>:d    2:w               {Compacted,$7.src}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     268436476:d               {I@1}
        send.slm (16|M0)         r8       r2      null:0  0x0            0x04200500           {A@1,$11} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (eq)f1.1   null<1>:d     r8.0<1;1,0>:d     0:w               {$11.dst}
(f1.1)  goto (16|M0)                         L3656                  L3656                
L3624:
        mov (16|M0)              r62.0<1>:d    -1:w                              
        goto (16|M0)                         L3656                  L3904                
L3656:
        join (16|M0)                         L3848                                
L3672:
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    0x400:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r8.0<1>:ud    r2.0<0;1,0>:ud    r40.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
(W)     add (1|M0)               r2.1<1>:ud    r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {I@2}
        mov (8|M0)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r9.0<1>:ud    r2.0<0;1,0>:ud    r41.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r11.1<2>:ud   r10.0<1;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r11.0<2>:d    r8.0<1;1,0>:d                   
        add (8|M8)               r13.1<2>:ud   r16.0<1;1,0>:ud   r2.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r13.0<2>:d    r9.0<1;1,0>:d                   
        send.ugm (16|M0)         r62      r11     null:0  0x0            0x08200580           {A@1,$12} // wr:4+0, rd:2; load.ugm.d32.a64
        goto (16|M0)                         L3848                  L3904                
L3848:
        join (16|M0)                         L3904                                
L3864:
(W)     mov (1|M0)               r2.0<1>:hf    -qnan(0x1FF):hf                             
        sync.nop                             null                             {Compacted,$12.dst}
(f0.1)  sel (16|M0)              r62.0<1>:d    r2.0<0;1,0>:w     0:w               {F@1}
L3904:
        join (16|M0)                         L3920                                
L3920:
        add (16|M0)              r64.0<1>:d    r40.0<1;1,0>:d    2048:w              
        send.slm (16|M0)         null     r64     r62:2   0x0            0x04000504           {A@1,$12} // wr:2+2, rd:0; store.slm.d32.a32
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$13} // wr:1+0, rd:1; fence.slm.none.group
        sync.nop                             null                             {Compacted,$10.src}
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$7.src}
(W)     mov (2|M0)               r3.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$13.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$14} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(W)     mov (1|M0)               r7.0<1>:f     0x10001400:f                              
(W)     send.slm (1|M0)          r8       r7      null:0  0x0            0x02108500           {A@1,$15} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r8.0<0;1,0>:d     0:w               {$15.dst}
(~f0.1) goto (16|M0)                         L4144                  L4144                
L4112:
        mov (16|M0)              r66.0<1>:d    0:w                              
        goto (16|M0)                         L4144                  L5080                
L4144:
        join (16|M0)                         L5080                                
L4160:
(f1.0)  goto (16|M0)                         L4208                  L4208                
L4176:
        send.slm (16|M0)         r68      r64     null:0  0x0            0x04200500           {$0} // wr:2+0, rd:2; load.slm.d32.a32
        goto (16|M0)                         L4208                  L4304                
L4208:
        join (16|M0)                         L4304                                
L4224:
        send.slm (16|M0)         r68      r64     null:0  0x0            0x04200500           {$0} // wr:2+0, rd:2; load.slm.d32.a32
        cmp (16|M0)   (eq)f1.1   null<1>:d     r68.0<1;1,0>:d    -1:w               {$0.dst}
(~f1.1) goto (16|M0)                         L4304                  L4304                
L4272:
        mov (16|M0)              r66.0<1>:d    0:w                              
        goto (16|M0)                         L4304                  L5080                
L4304:
        join (16|M0)                         L5080                                
L4320:
(W)     cmp (16|M0)   (eq)f0.1   null<1>:d     r5.5<0;1,0>:d     0:w              
(~f0.1) goto (16|M0)                         L4400                  L4400                
L4352:
        mov (16|M0)              r66.0<1>:d    0:w                              
        mov (16|M0)              r70.0<1>:d    3072:w                              
        goto (16|M0)                         L4400                  L5008                
L4400:
        join (16|M0)                         L5008                                
L4416:
        mov (16|M0)              r72.0<1>:d    0:w                              
        mov (16|M0)              r66.0<1>:d    0:w                              
(W)     mov (1|M0)               r47.1<1>:d    0:w                              
L4464:
(W)     shl (1|M0)               r47.2<1>:d    r47.1<0;1,0>:d    2:w               {I@1}
(W)     mov (1|M0)               r2.0<1>:ud    r47.2<0;1,0>:ud                  {I@1}
(W)     add (1|M0)               r7.0<1>:d     r47.2<0;1,0>:d    2048:w              
        sync.nop                             null                             {Compacted,$14.src}
(W)     send.slm (1|M0)          r3       r2      null:0  0x0            0x02108500           {A@2,$1} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     send.slm (1|M0)          r74      r7      null:0  0x0            0x02108500           {A@1,$2} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     cmp (16|M0)   (eq)f1.1   null<1>:d     r3.0<0;1,0>:d     0:w               {$1.dst}
(f1.1)  goto (16|M0)                         L4616                  L4616                
L4584:
        mov (16|M0)              r76.0<1>:d    0:w                              
        goto (16|M0)                         L4616                  L4808                
L4616:
        join (16|M0)                         L4808                                
L4632:
(W)     add (1|M0)               r2.0<1>:d     r47.2<0;1,0>:d    268436480:d              
(W)     send.slm (1|M0)          r75      r2      null:0  0x0            0x02108500           {A@1,$3} // wr:1+0, rd:1; load.slm.d32x1t.a32
        cmp (16|M0)   (gt)f0.1   null<1>:d     r75.0<0;1,0>:ud   r58.0<1;1,0>:ud  {$3.dst}
(~f0.1) goto (16|M0)                         L4728                  L4728                
L4696:
        mov (16|M0)              r76.0<1>:d    1:w                              
        goto (16|M0)                         L4728                  L4808                
L4728:
        join (16|M0)                         L4808                                
L4744:
        cmp (16|M0)   (lt)f1.1   null<1>:d     r47.1<0;1,0>:ud   r34.0<1;1,0>:ud 
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                             
(f1.1)  cmp (16|M0)   (eq)f1.1   null<1>:d     r75.0<0;1,0>:d    r58.0<1;1,0>:d  
(f1.1)  sel (16|M0)              r76.0<1>:d    r2.0<0;1,0>:w     0:w               {F@1}
L4808:
        join (16|M0)                         L4968                                
L4824:
        cmp (16|M0)   (lt)f0.1   null<1>:d     r47.1<0;1,0>:ud   r34.0<1;1,0>:ud 
(W)     add (1|M0)               r47.1<1>:d    r47.1<0;1,0>:d    1:w               {Compacted}
(W)     mov (1|M0)               r2.0<1>:hf    0x1:hf                              {I@4}
        sync.nop                             null                             {Compacted,$2.dst}
(f0.1)  cmp (16|M0)   (eq)f0.1   null<1>:d     r74.0<0;1,0>:d    r68.0<1;1,0>:d   {$0.dst}
(W)     cmp (16|M0)   (lt)f1.1   null<1>:d     r47.1<0;1,0>:ud   r5.5<0;1,0>:ud   {I@2}
(~f0.1) cmp (16|M0)   (lt)f0.1   null<1>:d     r74.0<0;1,0>:ud   r68.0<1;1,0>:ud 
        add (16|M0)              r66.0<1>:d    r66.0<1;1,0>:d    r76.0<1;1,0>:d   {Compacted}
(f0.1)  sel (16|M0)              r8.0<1>:d     r2.0<0;1,0>:w     0:w               {F@1}
        add (16|M0)              r72.0<1>:d    r72.0<1;1,0>:d    r8.0<1;1,0>:d    {Compacted,I@1}
(f1.1)  goto.b (16|M0)                       L4968                  L4464                
L4968:
        join (16|M0)                         L5008                                
L4984:
        shl (16|M0)              r2.0<1>:d     r72.0<1;1,0>:d    2:w               {Compacted,I@3}
        add (16|M0)              r70.0<1>:d    r2.0<1;1,0>:d     3072:w               {I@1}
L5008:
        join (16|M0)                         L5080                                
L5024:
        cmp (16|M0)   (eq)f0.1   null<1>:d     r68.0<1;1,0>:d    -1:w               {$0.dst}
(f0.1)  goto (16|M0)                         L5080                  L5080                
L5056:
        add (16|M0)              r2.0<1>:d     r34.0<1;1,0>:d    1:w               {Compacted,$14.src}
        send.slm (16|M0)         null     r70     r2:2    0x0            0x04000504           {A@1,$4} // wr:2+2, rd:0; store.slm.d32.a32
L5080:
        join (16|M0)                         L5096                                
L5096:
        sync.nop                             null                             {Compacted,$2.dst}
        sync.nop                             null                             {Compacted,$4.src}
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$0} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (1|M0)               r3.2<1>:f     0.0:f                               {Compacted,$14.src}
(W)     mov (2|M0)               r3.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$0.dst}
(W)     send.gtwy (1|M0)         null     r3      null:0  0x0            0x02000004           {A@2,$6} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
(f1.0)  goto (16|M0)                         L5576                  L5576                
L5216:
        shl (16|M0)              r2.0<1>:d     r66.0<1;1,0>:d    2:w               {Compacted,$6.src}
        add (16|M0)              r2.0<1>:d     r2.0<1;1,0>:d     3072:w               {I@1}
        send.slm (16|M0)         r60      r2      null:0  0x0            0x04200500           {A@1,$7} // wr:2+0, rd:2; load.slm.d32.a32
        add (16|M0)              r12.0<1>:d    r66.0<1;1,0>:d    2:w               {Compacted}
        shl (16|M0)              r14.0<1>:d    r12.0<1;1,0>:d    2:w               {Compacted,I@1}
        add (16|M0)              r2.0<1>:d     r66.0<1;1,0>:d    512:w               {Compacted,$7.src}
        addc (8|M0)              r16.0<1>:ud   r14.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shl (16|M0)              r8.0<1>:d     r60.0<1;1,0>:d    16:w               {Compacted,$7.dst}
        mov (8|M0)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        or (16|M0)               r10.0<1>:d    r8.0<1;1,0>:d     r34.0<1;1,0>:d   {Compacted,I@2}
        addc (8|M8)              r17.0<1>:ud   r15.0<1;1,0>:ud   r5.2<0;1,0>:ud   {AccWrEn}
        shl (16|M0)              r8.0<1>:d     r2.0<1;1,0>:d     2:w               {Compacted}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M0)              r26.0<1>:ud   r8.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn,Compacted,I@2}
        shr (16|M0)              r12.0<1>:ud   r12.0<1;1,0>:ud   30:w              
        mov (8|M0)               r28.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r27.0<1>:ud   r9.0<1;1,0>:ud    r4.4<0;1,0>:ud   {AccWrEn}
        shr (16|M0)              r2.0<1>:ud    r2.0<1;1,0>:ud    30:w              
        mov (8|M8)               r14.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        add3 (8|M0)              r19.1<2>:ud   r18.0<1;0>:ud     r12.0<1;0>:ud     r5.3<0>:ud       {I@5}
        add3 (8|M8)              r21.1<2>:ud   r24.0<1;0>:ud     r13.0<1;0>:ud     r5.3<0>:ud      
        add3 (8|M0)              r29.1<2>:ud   r28.0<1;0>:ud     r2.0<1;0>:ud      r4.5<0>:ud       {I@4}
        mov (8|M0)               r19.0<2>:d    r16.0<1;1,0>:d                  
        add3 (8|M8)              r31.1<2>:ud   r14.0<1;0>:ud     r3.0<1;0>:ud      r4.5<0>:ud       {I@5}
        mov (8|M8)               r21.0<2>:d    r17.0<1;1,0>:d                  
        mov (8|M0)               r29.0<2>:d    r26.0<1;1,0>:d                  
        mov (8|M8)               r31.0<2>:d    r27.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r19     r10:2   0x0            0x08000584           {A@3,$8} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r29     r34:2   0x0            0x08000584           {A@1,$9} // wr:4+2, rd:0; store.ugm.d32.a64
L5576:
        join (16|M0)                         L5592                                
L5592:
(W)     mov (1|M0)               r47.3<1>:d    r4.4<0;1,0>:d                   
(W)     mov (1|M0)               r47.4<1>:d    r4.5<0;1,0>:d                   
        sync.nop                             null                             {Compacted,$8.src}
        addc (8|M0)              r10.0<1>:ud   r47.3<0;1,0>:ud   r40.0<1;1,0>:ud  {AccWrEn,Compacted,I@2}
        add (16|M0)              r2.0<1>:d     r40.0<1;1,0>:d    4096:w               {$6.src}
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r11.0<1>:ud   r47.3<0;1,0>:ud   r41.0<1;1,0>:ud  {AccWrEn}
        cmp (16|M0)   (eq)f1.1   null<1>:d     r58.0<1;1,0>:d    0:w              
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(W)     addc (1|M0)              r7.0<1>:ud    r47.3<0;1,0>:ud   0x400:ud              {AccWrEn,$2.src}
        add (8|M0)               r13.1<2>:ud   r12.0<1;1,0>:ud   r47.4<0;1,0>:ud  {I@5}
(W)     mov (1|M0)               r17.0<1>:ud   acc0.0<0;1,0>:ud                 {Compacted}
        addc (8|M0)              r22.0<1>:ud   r7.0<0;1,0>:ud    r40.0<1;1,0>:ud  {AccWrEn,Compacted,I@3}
        send.slm (16|M0)         null     r2      r60:2   0x0            0x04000504           {$10} // wr:2+2, rd:0; store.slm.d32.a32
        mov (8|M0)               r12.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r23.0<1>:ud   r7.0<0;1,0>:ud    r41.0<1;1,0>:ud  {AccWrEn}
        add (8|M8)               r15.1<2>:ud   r18.0<1;1,0>:ud   r47.4<0;1,0>:ud 
(W)     add (1|M0)               r6.1<1>:ud    r17.0<0;1,0>:ud   r47.4<0;1,0>:ud  {I@5}
        add (16|M0)              r2.0<1>:d     r66.0<1;1,0>:d    1:w               {Compacted,$10.src}
        mov (8|M8)               r18.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
(~f1.1) sel (16|M0)              r8.0<1>:d     r60.0<1;1,0>:d    0:w              
        mov (8|M0)               r13.0<2>:d    r10.0<1;1,0>:d                  
        mov (8|M8)               r15.0<2>:d    r11.0<1;1,0>:d                  
        add (8|M0)               r24.1<2>:ud   r12.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@6}
(~f1.0) sel (16|M0)              r20.0<1>:d    r2.0<1;1,0>:d     0:w               {I@6}
        add (8|M8)               r26.1<2>:ud   r18.0<1;1,0>:ud   r6.1<0;1,0>:ud   {I@6}
        mov (8|M0)               r24.0<2>:d    r22.0<1;1,0>:d                  
        mov (8|M8)               r26.0<2>:d    r23.0<1;1,0>:d                  
        send.ugm (16|M0)         null     r13     r8:2    0x0            0x08000584           {A@6,$11} // wr:4+2, rd:0; store.ugm.d32.a64
        send.ugm (16|M0)         null     r24     r20:2   0x0            0x08000584           {A@1,$13} // wr:4+2, rd:0; store.ugm.d32.a64
(~f0.0) goto (16|M0)                         L6432                  L6432                
L6016:
(W)     mov (1|M0)               r2.0<1>:f     0x10001400:f                              
(W)     addc (1|M0)              r3.0<1>:ud    r47.3<0;1,0>:ud   0xC00:ud              {AccWrEn}
        sync.nop                             null                             {Compacted,F@1}
(W)     send.slm (1|M0)          r78      r2      null:0  0x0            0x02108500           {$14} // wr:1+0, rd:1; load.slm.d32x1t.a32
(W)     mov (1|M0)               r7.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
(W)     mov (2|M0)               r9.0<1>:f     r5.0<1;1,0>:f                    {Compacted,$11.src}
(W)     mov (1|M0)               r8.0<2>:f     r3.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r7.0<0;1,0>:ud    r47.4<0;1,0>:ud  {I@1}
(W)     cmp (1|M0)    (eq)f0.1   r6.1<1>:d     r78.0<0;1,0>:d    0:w               {$14.dst}
(W)     cmp (16|M0)   (eq)f0.0   null<1>:d     r78.0<0;1,0>:d    0:w               {Compacted}
(W)     send.ugm (1|M0)          null     r8      r78:1   0x0            0x02008584           {A@1,$15} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(W)     mov (1|M0)               r10.0<1>:d    -r6.1<0;1,0>:d                   {I@2}
(W)     send.ugm (1|M0)          null     r9      r10:1   0x0            0x02008584           {A@1,$1} // wr:1+1, rd:0; store.ugm.d32x1t.a64
(f0.0)  goto (16|M0)                         L6272                  L6272                
L6200:
(W)     mov (1|M0)               r2.0<1>:d     r5.4<0;1,0>:d                   
(W)     mov (1|M0)               r2.1<1>:d     r78.0<0;1,0>:d                  
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud                  
(W)     mov (2|M0)               r7.0<1>:f     r2.0<1;1,0>:f                    {Compacted,A@2}
(W)     send.ugm (1|M0)          null     r3      r7:1    0x0            0x02009584           {A@1,$3} // wr:1+1, rd:0; store.ugm.d32x2t.a64
L6272:
        join (16|M0)                         L6432                                
L6288:
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    0x800:ud              {AccWrEn}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted,$3.src}
        sync.nop                             null                             {Compacted,$15.src}
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@2}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {I@1}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$4} // wr:1+0, rd:1; load.ugm.d32x1t.a64
(W)     add (1|M0)               r6.1<1>:d     r7.0<0;1,0>:d     1:w               {Compacted,$4.dst}
(W)     add (1|M0)               r8.2<1>:d     r7.0<0;1,0>:d     3:w               {Compacted}
        sync.nop                             null                             {Compacted,$1.src}
(W)     cmp (1|M0)    (lt)f0.0   r10.0<1>:ud   r6.1<0;1,0>:ud    0xFFFFFFFE:ud              {I@2}
(W)     bfn.0xD8 (1|M0)          r12.0<1>:ud   r10.0<0;0>:ud     r6.1<0;0>:ud      r8.2<0>:ud       {I@1} // s0&s1|~s0&s2
(W)     send.ugm (1|M0)          null     r8      r12:1   0x0            0x02008584           {A@1,$6} // wr:1+1, rd:0; store.ugm.d32x1t.a64
L6432:
        join (16|M0)                         L6448                                
L6448:
        sync.allwr                           ($0,$2)                
(W)     send.slm (1|M0)          r2       r33     null:0  0x0            0x0210001F           {$7} // wr:1+0, rd:1; fence.slm.none.group
(W)     mov (8|M0)               null<1>:ud    r2.0<1;1,0>:ud                   {$7.dst}
        sync.nop                             null                             {Compacted,$3.src}
(W)     send.ugm (1|M0)          r3       r33     null:0  0x0            0x0210001F           {$8} // wr:1+0, rd:1; fence.ugm.none.group
(W)     mov (1|M0)               r7.2<1>:f     0.0:f                               {Compacted}
(W)     mov (2|M0)               r7.10<1>:ub   r33.11<0;1,0>:ub                 {F@1}
(W)     mov (8|M0)               null<1>:ud    r3.0<1;1,0>:ud                   {$8.dst}
(W)     send.gtwy (1|M0)         null     r7      null:0  0x0            0x02000004           {A@2,$10} // wr:1+0, rd:0; signal barrier
(W)     sync.bar                             null                            
        cmp (16|M0)   (eq)f0.1   null<1>:d     r60.0<1;1,0>:d    0:w              
(~f0.1) cmp (16|M0)   (eq)f0.1   null<1>:d     r58.0<1;1,0>:d    0:w              
(f0.1)  goto (16|M0)                         L6896                  L6896                
L6640:
(W)     addc (1|M0)              r2.0<1>:ud    r4.2<0;1,0>:ud    0x800:ud              {AccWrEn}
        add (16|M0)              r10.0<1>:d    r60.0<1;1,0>:d    255:w               {Compacted,$1.src}
(W)     mov (1|M0)               r3.0<1>:ud    acc0.0<0;1,0>:ud                 {Compacted}
        sync.allrd                           ($6,$11,$15)                
(W)     mov (1|M0)               r8.0<2>:f     r2.0<0;1,0>:f                    {Compacted,I@3}
(W)     add (1|M0)               r8.1<2>:ud    r3.0<0;1,0>:ud    r4.3<0;1,0>:ud   {I@1}
        shl (16|M0)              r12.0<1>:d    r10.0<1;1,0>:d    2:w               {Compacted}
        sync.nop                             null                             {Compacted,$10.src}
(W)     send.ugm (1|M0)          r7       r8      null:0  0x0            0x02108580           {A@1,$14} // wr:1+0, rd:1; load.ugm.d32x1t.a64
        addc (8|M0)              r14.0<1>:ud   r12.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn,Compacted,I@1}
        shr (16|M0)              r10.0<1>:ud   r10.0<1;1,0>:ud   30:w              
        mov (8|M0)               r16.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r15.0<1>:ud   r13.0<1;1,0>:ud   r4.2<0;1,0>:ud   {AccWrEn}
        add3 (8|M0)              r17.1<2>:ud   r16.0<1;0>:ud     r10.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        mov (8|M0)               r17.0<2>:d    r14.0<1;1,0>:d                  
        sync.nop                             null                             {Compacted,$13.src}
        add3 (8|M8)              r19.1<2>:ud   r22.0<1;0>:ud     r11.0<1;0>:ud     r4.3<0>:ud       {I@2}
        mov (8|M8)               r19.0<2>:d    r15.0<1;1,0>:d                  
        mov (16|M0)              r2.0<1>:f     r7.0<0;1,0>:f                    {Compacted,$14.dst}
        send.ugm (16|M0)         null     r17     r2:2    0x0            0x08000584           {A@1,$2} // wr:4+2, rd:0; store.ugm.d32.a64
L6896:
        join (16|M0)                         L6912                                
L6912:
        cmp (16|M0)   (gt)f0.0   null<1>:d     r5.6<0;1,0>:ud    r34.0<1;1,0>:ud 
(f0.0)  cmp (16|M0)   (eq)f0.0   null<1>:d     r6.0<0;1,0>:d     1:w              
(~f0.0) goto (16|M0)                         L7272                  L7272                
L6960:
        addc (8|M0)              r2.0<1>:ud    r4.0<0;1,0>:ud    r40.0<1;1,0>:ud  {AccWrEn,Compacted,$2.src}
        sync.allrd                           ($6,$15)                
        mov (8|M0)               r8.0<1>:ud    acc0.0<1;1,0>:ud                 {Compacted,$11.src}
        addc (8|M8)              r3.0<1>:ud    r4.0<0;1,0>:ud    r41.0<1;1,0>:ud  {AccWrEn}
        add (8|M0)               r11.1<2>:ud   r8.0<1;1,0>:ud    r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r10.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$1.src}
        mov (8|M0)               r11.0<2>:d    r2.0<1;1,0>:d                   
        add (8|M8)               r13.1<2>:ud   r10.0<1;1,0>:ud   r4.1<0;1,0>:ud   {I@2}
        mov (8|M8)               r13.0<2>:d    r3.0<1;1,0>:d                   
        addc (8|M0)              r18.0<1>:ud   r4.6<0;1,0>:ud    r40.0<1;1,0>:ud  {AccWrEn,Compacted}
        send.ugm (16|M0)         r16      r11     null:0  0x0            0x08200580           {A@2,$4} // wr:4+0, rd:2; load.ugm.d32.a64
        mov (8|M0)               r22.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted}
        addc (8|M8)              r19.0<1>:ud   r4.6<0;1,0>:ud    r41.0<1;1,0>:ud  {AccWrEn}
        sync.nop                             null                             {Compacted,$9.src}
        add (8|M0)               r28.1<2>:ud   r22.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r24.0<1>:ud   acc0.0<1;1,0>:ud                 {Compacted,$13.src}
        mov (8|M0)               r28.0<2>:d    r18.0<1;1,0>:d                  
        add (8|M8)               r30.1<2>:ud   r24.0<1;1,0>:ud   r4.7<0;1,0>:ud   {I@2}
        mov (8|M8)               r30.0<2>:d    r19.0<1;1,0>:d                  
        shl (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    2:w               {Compacted,$4.dst}
        add (16|M0)              r16.0<1>:d    r16.0<1;1,0>:d    4096:w               {I@1}
        send.slm (16|M0)         r20      r16     null:0  0x0            0x04200500           {A@1,$7} // wr:2+0, rd:2; load.slm.d32.a32
        add (16|M0)              r26.0<1>:d    r20.0<1;1,0>:d    -1:w               {Compacted,$7.dst}
        send.ugm (16|M0)         null     r28     r26:2   0x0            0x08000584           {A@1,$8} // wr:4+2, rd:0; store.ugm.d32.a64
L7272:
        join (16|M0)                         L7288                                
L7288:
(W)     mov (8|M0)               r127.0<1>:f   r33.0<1;1,0>:f                   {Compacted}
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT,A@1} // wr:1+0, rd:0; end of thread
L7312:
(W)     mov (16|M0)              null<1>:ud    0x8DC3DA2F:ud                             
(W)     mov (16|M0)              null<1>:ud    0xA52D4099:ud                             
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
