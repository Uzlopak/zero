// LSC and sync. The memory, fence and barrier messages are `send`s with a descriptor, which every assembler takes:
// only a probe kernel says whether they work. Here are the sync instructions themselves.
(W) sync.nop null
(W) sync.allrd null
(W) sync.allwr null
(W) sync.fence null
(W) sync.bar null
(W) sync.host null
