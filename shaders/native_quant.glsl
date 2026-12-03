// Native SafeTensors stores adjacent FP4 nibbles, unlike the GGUF interleave.
float native_e4m3(uint code) {
    uint e=(code>>3u)&15u, m=code&7u;
    float v=e==0u?float(m)*(1.0/512.0):uintBitsToFloat(((e+120u)<<23u)|(m<<20u));
    return (code&128u)!=0u?-v:v;
}
float native_e8m0(uint code) {
    // Code zero is 2^-127, a subnormal FP32; 255 must be rejected by the loader.
    return code==0u?uintBitsToFloat(0x00400000u):uintBitsToFloat(code<<23u);
}
