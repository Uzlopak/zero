#ifndef ZERO_NVFP4_ACTIVATION_LAYOUT_HPP
#define ZERO_NVFP4_ACTIVATION_LAYOUT_HPP

// Host ownership regression and GLSL producer share the K16 panel stride.
// Each physical SIMD8 subgroup writes two panels of one K32 activation tile.
#define NVFP4_PACKED_K16_STRIDE(subgroups) (2u * (subgroups))

#endif
