// One physical SIMD8 lane computes this entire eight-term dot product.
// The explicit FMA order preserves the reference result on that lane.
float dot_panel(vec4 front, vec4 back, vec4 a, vec4 b) {
    float v = back.w * b.w;
    v = fma(back.z, b.z, v);
    v = fma(back.y, b.y, v);
    v = fma(back.x, b.x, v);
    v = fma(front.w, a.w, v);
    v = fma(front.z, a.z, v);
    v = fma(front.y, a.y, v);
    return fma(front.x, a.x, v);
}
