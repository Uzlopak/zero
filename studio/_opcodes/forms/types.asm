// BF16 and FP16 conversions, and mad with a 16-bit float in each position. The vISA documentation (studio/_iga/visa)
// lists BF only beside F; the last lines ask what the assembler says to the others.
(W) mov (8|M0) r10.0<1>:f r2.0<1;1,0>:bf
(W) mov (8|M0) r10.0<1>:f r2.8<1;1,0>:bf
(W) mov (16|M0) r10.0<1>:f r2.0<1;1,0>:bf
(W) mov (8|M0) r10.0<1>:f r2.0<2;1,0>:bf
(W) mov (8|M0) r10.0<1>:bf r2.0<1;1,0>:f
(W) mov (16|M0) r10.0<1>:bf r2.0<1;1,0>:f
(W) mov (8|M0) r10.0<2>:bf r2.0<1;1,0>:f
(W) mov (8|M0) r10.0<1>:f r2.0<1;1,0>:hf
(W) mov (16|M0) r10.0<1>:f r2.0<1;1,0>:hf
(W) mov (8|M0) r10.0<1>:f r2.0<2;1,0>:hf
(W) mov (8|M0) r10.0<1>:hf r2.0<1;1,0>:f
(W) mov (16|M0) r10.0<1>:hf r2.0<1;1,0>:f
(W) mov (8|M0) r10.0<2>:hf r2.0<1;1,0>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:bf r3.0<1;0>:f r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:bf r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:bf
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:f r4.0<2>:bf
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:bf r4.0<1>:bf
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:bf r3.0<1;0>:bf r4.0<1>:bf
(W) mad (16|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:bf r4.0<1>:f
(W) mad (8|M0) r10.0<1>:bf r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:hf r3.0<1;0>:f r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:hf r4.0<1>:f
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:hf
(W) mad (8|M0) r10.0<1>:hf r2.0<1;0>:f r3.0<1;0>:f r4.0<1>:f
(W) mov (8|M0) r10.0<1>:hf r2.0<1;1,0>:bf
(W) mov (8|M0) r10.0<1>:bf r2.0<1;1,0>:hf
(W) mov (8|M0) r10.0<1>:bf r2.0<1;1,0>:d
(W) mov (8|M0) r10.0<1>:d r2.0<1;1,0>:bf
(W) mad (8|M0) r10.0<1>:f r2.0<1;0>:hf r3.0<1;0>:bf r4.0<1>:f
