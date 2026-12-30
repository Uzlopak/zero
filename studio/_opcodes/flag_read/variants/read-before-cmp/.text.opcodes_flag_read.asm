// opcodes_flag_read: is a flag that `cmp` has just written right when read as a register (`mov r, f1.0:uw`)? Each slot
// runs 1,000 rounds whose flag value changes every round and counts the rounds in which the read did not give this round's
// value. 0: right. f0.0 runs the loop; f1.0 and f1.1 are probed. Written by hand (tool/flow.cpp).
L0:
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     and (1|M0)               r127.0<1>:uw  r0.4<0;1,0>:uw    0xFF:uw
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:ud              {I@2}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     mad (1|M0)               r127.2<1>:ud  r127.2<0;0>:ud    r127.0<0;0>:uw    0x60:uw              {I@1}
(W)     mov (8|M0)               r4.0<1>:ud    r1.0<1;1,0>:ud
(W)     send.dc0 (8|M0)          r1       r127    null:0  0x0            0x022843FD           {A@1,$0}
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x40:uw              {$0.src}
(W)     send.dc0 (8|M0)          r3       r127    null:0  0x0            0x021842FD           {A@1,$1}
        nop
        nop
(W)     mov (8|M0)               r127.0<1>:ud  0x0:ud                              {$1.src}
(W)     and (1|M0)               r127.2<1>:ud  r0.0<0;1,0>:ud    0xFFFFFFC0:ud
(W)     add (1|M0)               r127.2<1>:ud  r127.2<0;1,0>:ud  0x0:ud              {I@1}
(W)     send.dc0 (8|M0)          r5       r127    null:0  0x0            0x022843FD           {A@1,$2}

(W)     sync.allwr null
(W)     or (1|M0)                cr0.0<1>:ud   cr0.0<0;1,0>:ud   0x4C0:uw              {A@1}
(W)     mov (8|M0)               r127.0<1>:ud  r0.0<1;1,0>:ud                        {A@1}
(W)     mov (2|M0)               r3.0<1>:ud    r5.2<1;1,0>:ud
(W)     mov (8|M0)               r40.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r41.0<1>:d    0:w
(W)     mov (8|M0)               r42.0<1>:d    0:w
(W)     mov (8|M0)               r43.0<1>:d    0:w
(W)     mov (8|M0)               r44.0<1>:d    0:w
(W)     mov (8|M0)               r45.0<1>:d    0:w
(W)     mov (8|M0)               r46.0<1>:d    0:w
(W)     mov (8|M0)               r47.0<1>:d    0:w
(W)     mov (8|M0)               r48.0<1>:d    0:w
(W)     mov (8|M0)               r49.0<1>:d    0:w
(W)     mov (8|M0)               r50.0<1>:d    0:w
(W)     mov (8|M0)               r51.0<1>:d    0:w
(W)     mov (8|M0)               r52.0<1>:d    0:w
(W)     mov (8|M0)               r53.0<1>:d    0:w
(W)     mov (8|M0)               r54.0<1>:d    0:w
(W)     mov (8|M0)               r55.0<1>:d    0:w
(W)     mov (8|M0)               r76.0<1>:ud   0xFF:uw
(W)     mov (8|M0)               r77.0<1>:ud   0:uw

// slot 0, control: the read comes before the cmp, so it gets the round before's value. The probe must count wrong rounds.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L10:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r40.0<1>:d    r40.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L10

// slot 1: the read with {A@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L11:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r41.0<1>:d    r41.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L11

// slot 2: the read with {I@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L12:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {I@1}
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r42.0<1>:d    r42.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L12

// slot 3: a sync.nop {A@1} between the cmp and the read.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L13:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r43.0<1>:d    r43.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L13

// slot 4: 1 instruction between.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L14:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r44.0<1>:d    r44.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L14

// slot 5: 2 between.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L15:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r45.0<1>:d    r45.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L15

// slot 6: 4 between.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L16:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r46.0<1>:d    r46.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L16

// slot 7: 6 between.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L17:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r47.0<1>:d    r47.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L17

// slot 8: 10 between.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L18:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
(W)     mov (8|M0)               r88.0<1>:d    0:w
(W)     mov (8|M0)               r89.0<1>:d    0:w
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r48.0<1>:d    r48.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L18

// slot 9: the flag written by a float cmp, read by the integer pipe with {A@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L19:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     mov (8|M0)               r74.0<1>:f    r70.0<8;8,1>:d                          {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:f     r74.0<8;8,1>:f    0.0:f                 {F@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   0xFF:uw               {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r49.0<1>:d    r49.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L19

// slot 10: a cmp of one lane writes bit 0; the read with {A@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L20:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     cmp (1|M0) (ne)f1.0      null<1>:d     r70.0<0;1,0>:d    0:w                   {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r70.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r50.0<1>:d    r50.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L20

// slot 11: a cmp of 16 lanes; the read with {A@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L21:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    0xFFFF:uw             {I@1}
(W)     cmp (16|M0) (ne)f1.0     null<1>:d     r70.0<0;1,0>:d    0:w                   {I@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw                          {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {A@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r51.0<1>:d    r51.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L21

// slot 12: control. The flag read as a predicate, by the next instruction.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L22:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     mul (8|M0)               r71.0<1>:d    r70.0<8;8,1>:d    255:w                 {I@1}
(W)     cmp (8|M0) (ne)f1.0      null<1>:d     r70.0<8;8,1>:d    0:w                   {I@1}
(W&f1.0) sel (8|M0)              r62.0<1>:ud   r76.0<8;8,1>:ud   r77.0<8;8,1>:ud
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r71.0<8;8,1>:ud       {A@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r52.0<1>:d    r52.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L22

// slot 13: the sequence of expert_pool_plan (2026-12-26). p is the round's parity. f1.0 is first set to !p. Then
// f1.0 = lt(k0, k1), f1.1 = eq(k0, k1), f1.1 &= lt(s0, s1), f1.0 |= f1.1, with k0 = 1 - p, k1 = 1, s0 = 1, s1 = 0:
// the result is p, so an `or` that reads f1.0 from before the first cmp is wrong in every round.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
(W)     mov (8|M0)               r78.0<1>:d    1:w
L23:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     xor (8|M0)               r72.0<1>:ud   r70.0<8;8,1>:ud   1:uw                  {I@1}
(W)     cmp (1|M0) (ne)f1.0      null<1>:d     r72.0<0;1,0>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     cmp (1|M0) (lt)f1.0      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W)     cmp (1|M0) (eq)f1.1      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W&f1.1) cmp (1|M0) (lt)f1.1     null<1>:d     r78.0<0;1,0>:d    r77.0<0;1,0>:d
(W)     or (1|M0)                f1.0<1>:uw    f1.0<0;1,0>:uw    f1.1<0;1,0>:uw        {A@1}
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
(W)     mov (8|M0)               r88.0<1>:d    0:w
(W)     mov (8|M0)               r89.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r70.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r53.0<1>:d    r53.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L23

// slot 14: the same with 4 instructions before the `or`.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L24:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     xor (8|M0)               r72.0<1>:ud   r70.0<8;8,1>:ud   1:uw                  {I@1}
(W)     cmp (1|M0) (ne)f1.0      null<1>:d     r72.0<0;1,0>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     cmp (1|M0) (lt)f1.0      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W)     cmp (1|M0) (eq)f1.1      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W&f1.1) cmp (1|M0) (lt)f1.1     null<1>:d     r78.0<0;1,0>:d    r77.0<0;1,0>:d
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     or (1|M0)                f1.0<1>:uw    f1.0<0;1,0>:uw    f1.1<0;1,0>:uw        {A@1}
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
(W)     mov (8|M0)               r88.0<1>:d    0:w
(W)     mov (8|M0)               r89.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r70.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r54.0<1>:d    r54.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L24

// slot 15: as slot 13, the `or` with {I@1}.
(W)     mov (8|M0)               r61.0<1>:d    0:w                                     {A@1}
L25:
        sync.nop                             null                             {A@1}
(W)     and (8|M0)               r70.0<1>:d    r61.0<8;8,1>:d    1:w
(W)     xor (8|M0)               r72.0<1>:ud   r70.0<8;8,1>:ud   1:uw                  {I@1}
(W)     cmp (1|M0) (ne)f1.0      null<1>:d     r72.0<0;1,0>:d    0:w                   {I@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     cmp (1|M0) (lt)f1.0      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W)     cmp (1|M0) (eq)f1.1      null<1>:d     r72.0<0;1,0>:d    r78.0<0;1,0>:d
(W&f1.1) cmp (1|M0) (lt)f1.1     null<1>:d     r78.0<0;1,0>:d    r77.0<0;1,0>:d
(W)     or (1|M0)                f1.0<1>:uw    f1.0<0;1,0>:uw    f1.1<0;1,0>:uw        {I@1}
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r80.0<1>:d    0:w
(W)     mov (8|M0)               r81.0<1>:d    0:w
(W)     mov (8|M0)               r82.0<1>:d    0:w
(W)     mov (8|M0)               r83.0<1>:d    0:w
(W)     mov (8|M0)               r84.0<1>:d    0:w
(W)     mov (8|M0)               r85.0<1>:d    0:w
(W)     mov (8|M0)               r86.0<1>:d    0:w
(W)     mov (8|M0)               r87.0<1>:d    0:w
(W)     mov (8|M0)               r88.0<1>:d    0:w
(W)     mov (8|M0)               r89.0<1>:d    0:w
        sync.nop                             null                             {A@1}
(W)     mov (8|M0)               r62.0<1>:ud   f1.0<0;1,0>:uw
(W)     and (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {A@1}
(W)     xor (8|M0)               r62.0<1>:ud   r62.0<8;8,1>:ud   r70.0<8;8,1>:ud       {I@1}
(W)     sel (8|M0) (lt)f0.1      r62.0<1>:ud   r62.0<8;8,1>:ud   1:uw                  {I@1}
(W)     add (8|M0)               r55.0<1>:d    r55.0<8;8,1>:d    r62.0<8;8,1>:d        {I@1}
(W)     add (8|M0)               r61.0<1>:d    r61.0<8;8,1>:d    1:w                   {A@1}
(W)     cmp (8|M0) (lt)f0.0      null<1>:d     r61.0<8;8,1>:d    1000:w                {I@1}
(W&f0.0) jmpi                                  L25

        sync.nop                             null                             {A@1}
(W)     send.ugm (1|M0)          null     r3      r40:4   0x0            0x0200E584           {A@1,$0}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$0.src}
(W)     send.ugm (1|M0)          null     r3      r44:4   0x0            0x0200E584           {A@1,$1}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$1.src}
(W)     send.ugm (1|M0)          null     r3      r48:4   0x0            0x0200E584           {A@1,$2}
(W)     add (1|M0)               r3.0<1>:ud    r3.0<0;1,0>:ud    128:w                 {$2.src}
(W)     send.ugm (1|M0)          null     r3      r52:4   0x0            0x0200E584           {A@1,$3}
(W)     sync.allwr null
(W)     send.gtwy (1|M0)         null     r127    null:0  0x0            0x02000010           {EOT}
        illegal
        illegal
        illegal
        illegal
