#ifndef ZERO_NVFP4_DOWN_VALUES_GLSL
#define ZERO_NVFP4_DOWN_VALUES_GLSL
// Packed row tiles store four adjacent FP4 nibbles in each uint half.
// Preserve sign bits (including -0) while decoding twice-E2M1 magnitudes;
// nvfp4_scale supplies the compensating half-scale in the projection.
vec4 down_fp4(uint packed) {
    const uvec4 shifts=uvec4(0u,4u,8u,12u);
    uvec4 nibbles=(uvec4(packed)>>shifts)&15u;
    uvec4 magnitude=(uvec4(0xc8643210u)>>((nibbles&7u)*4u))&15u;
    return uintBitsToFloat(floatBitsToUint(vec4(magnitude))|((nibbles&8u)<<28u));
}
#endif
