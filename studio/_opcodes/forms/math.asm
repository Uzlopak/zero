// Transcendentals and norms: EXP, LOG, POW, RSQRT, RSQTM, SQRT, SQRTM, INV, INVM. SQRTM is the madm sequence after
// rsqtm; iga64 has no mnemonic of its own for it.
(W) math.exp (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.log (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.pow (8|M0) r10.0<1>:f r2.0<8;8,1>:f r3.0<8;8,1>:f {$0}
(W) math.sqt (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.rsqt (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.inv (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.fdiv (8|M0) r10.0<1>:f r2.0<8;8,1>:f r3.0<8;8,1>:f {$0}
(W) math.invm (8|M0) (eo)f0.0 r10.mme0<1>:f r2.nomme<8;8,1>:f r3.nomme<8;8,1>:f {$0}
(W) math.rsqtm (8|M0) (eo)f0.0 r10.mme0<1>:f r2.nomme<8;8,1>:f {$0}
(W) madm (8|M0) r10.mme1<1>:f r2.nomme<1;0>:f r3.nomme<1;0>:f r4.mme0<1>:f
(W) math.sin (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.cos (8|M0) r10.0<1>:f r2.0<8;8,1>:f {$0}
(W) math.iqot (8|M0) r10.0<1>:d r2.0<8;8,1>:d r3.0<8;8,1>:d {$0}
(W) math.irem (8|M0) r10.0<1>:d r2.0<8;8,1>:d r3.0<8;8,1>:d {$0}
