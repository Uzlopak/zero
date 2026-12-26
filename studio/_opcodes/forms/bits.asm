// Bit hacks and counters: BFN, BFE, BFI, BFREV, CBIT, FBH, FBL, LZD, ROL, ROR.
(W) bfn.0xF8 (8|M0) r10.0<1>:ud r2.0<1;0>:ud r3.0<1;0>:ud r4.0<1>:ud
(W) bfe (8|M0) r10.0<1>:ud r2.0<1;0>:ud r3.0<1;0>:ud r4.0<1>:ud
(W) bfi1 (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud
(W) bfi2 (8|M0) r10.0<1>:ud r2.0<1;0>:ud r3.0<1;0>:ud r4.0<1>:ud
(W) bfrev (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud
(W) cbit (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud
(W) fbh (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud
(W) fbh (8|M0) r10.0<1>:d r2.0<8;8,1>:d
(W) fbl (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud
(W) lzd (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud
(W) rol (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud
(W) ror (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud
