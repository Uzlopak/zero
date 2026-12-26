// Matrix and AI: DPAS, DPASW, DP4A, MADW, and mad with each operand type in each position.
(W) dpas.8x8 (8|M0) r10:f null:f r2:hf r20.0:hf {$0}
(W) dpas.8x8 (8|M0) r10:f null:f r2:bf r20.0:bf {$0}
(W) dpasw.8x8 (8|M0) r10:f null:f r2:hf r20.0:hf {$0}
(W) dp4a (8|M0) r10.0<1>:d r2.0<1;0>:d r3.0<1;0>:b r4.0<1>:b
(W) madw (8|M0) r10.0<1>:d r2.0<1;0>:d r3.0<1;0>:d r4.0<1>:d
(W) mad (8|M0) r10.0<1>:d r2.0<1;0>:d r3.0<1;0>:w r4.0<1>:w
(W) mad (8|M0) r10.0<1>:q r2.0<1;0>:q r3.0<1;0>:d r4.0<1>:d
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:bf r3.0<1;0>:f r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:bf r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:bf
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:hf r3.0<1;0>:f r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:hf r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:hf
