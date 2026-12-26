// Multi-word and addresses: ADD3, ADD3O, ADDC, SUBB, MULH (mul + mach), ADDR_ADD (add to a0).
(W) add3 (8|M0) r10.0<1>:d r2.0<1;0>:d r3.0<1;0>:d r4.0<1>:d
(W) add3 (8|M0) (ov)f0.0 r10.0<1>:d r2.0<1;0>:d r3.0<1;0>:d r4.0<1>:d
(W) add3 (8|M0) (ov)f0.0 r10.0<1>:ud r2.0<1;0>:ud r3.0<1;0>:ud r4.0<1>:ud
(W) addc (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud {AccWrEn}
(W) subb (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud {AccWrEn}
(W) mul (8|M0) acc0.0<1>:ud r2.0<8;8,1>:ud r3.0<16;8,2>:uw
(W) mach (8|M0) r10.0<1>:ud r2.0<8;8,1>:ud r3.0<8;8,1>:ud {AccWrEn}
(W) mul (8|M0) r10.0<1>:q r2.0<8;8,1>:d r3.0<8;8,1>:d
(W) add (8|M0) r10.0<1>:q r2.0<4;4,1>:q r3.0<4;4,1>:q
(W) add (1|M0) a0.0<1>:uw a0.0<0;1,0>:uw 0x20:uw
