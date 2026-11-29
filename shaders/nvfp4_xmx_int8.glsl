#define I8A coopmat<int8_t, gl_ScopeSubgroup, 8, 32, gl_MatrixUseA>
#define I8B coopmat<int8_t, gl_ScopeSubgroup, 32, 8, gl_MatrixUseB>
#define I32C coopmat<int, gl_ScopeSubgroup, 8, 8, gl_MatrixUseAccumulator>

uint i8_pack(ivec4 q) {
    uvec4 bytes = (uvec4(q) & 255u) << uvec4(0u, 8u, 16u, 24u);
    return bytes.x | bytes.y | bytes.z | bytes.w;
}

uint fp4_codes_i8(uint packed) {
    uvec4 codes = (uvec4(packed) >> uvec4(0u, 4u, 8u, 12u)) & 15u;
    ivec4 magnitude = ivec4((uvec4(0xc8643210u) >> ((codes & 7u) * 4u)) & 15u);
    return i8_pack(mix(magnitude, -magnitude, notEqual(codes & 8u, uvec4(0u))));
}

uint quantize_i8_group(vec4 x, out float scale) {
    vec4 a = abs(x);
    float peak = max(max(a.x, a.y), max(a.z, a.w));
    // Four adjacent lanes cover each independent 16-value activation group.
    peak = max(peak, subgroupShuffleXor(peak, 1u));
    peak = max(peak, subgroupShuffleXor(peak, 2u));
    scale = peak / 127.0;
    ivec4 q = scale == 0.0 ? ivec4(0) : ivec4(clamp(roundEven(x / scale), -127.0, 127.0));
    return i8_pack(q);
}

I8B unpack_i8_fragment(uvec4 packed, uint lane_half) {
    // ANV SIMD16 gives lanes 0..7 K offsets 0..3 of each eight-weight
    // segment and lanes 8..15 offsets 4..7, one output column per lane pair.
    packed >>= lane_half * 16u;
    I8B b;
    [[unroll]] for (uint segment = 0u; segment < 4u; ++segment) {
        uint codes = fp4_codes_i8(packed[segment]);
        [[unroll]] for (uint byte_pos = 0u; byte_pos < 4u; ++byte_pos)
            b[segment * 4u + byte_pos] = int8_t(codes >> (byte_pos * 8u));
    }
    return b;
}

float nvfp4_i8_weight_scale(uint exponents, uint group) {
    return nvfp4_scale((exponents >> (group * 8u)) & 255u) * 0.5;
}

void i8_accumulate_anv(inout vec2 sum, I32C product, float a_scale, float b_scale) {
    uint lane = gl_SubgroupInvocationID;
    uint col = lane & 7u, row = lane >> 3u;
    // ANV's row-major accumulator distributes component i at lane + 16*i.
    // Rows 0..3 and 4..7 carry separate K16 products for the same tokens.
    float weight0 = subgroupShuffle(b_scale, col);
    sum.x = fma(float(product[0]), subgroupShuffle(a_scale, row) * weight0, sum.x);
    sum.y = fma(float(product[1]), subgroupShuffle(a_scale, row + 2u) * weight0, sum.y);
    float weight1 = subgroupShuffle(b_scale, col + 8u);
    sum.x = fma(float(product[2]), subgroupShuffle(a_scale, row + 4u) * weight1, sum.x);
    sum.y = fma(float(product[3]), subgroupShuffle(a_scale, row + 6u) * weight1, sum.y);
}
