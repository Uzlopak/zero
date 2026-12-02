#define I8A coopmat<int8_t, gl_ScopeSubgroup, 8, 32, gl_MatrixUseA>
#define I8B coopmat<int8_t, gl_ScopeSubgroup, 32, 8, gl_MatrixUseB>
#define I32C coopmat<int, gl_ScopeSubgroup, 8, 8, gl_MatrixUseAccumulator>
#ifdef XMX_INT8
#extension GL_EXT_shader_explicit_arithmetic_types_int8 : require
#extension GL_KHR_shader_subgroup_shuffle : require
#extension GL_EXT_control_flow_attributes : require
#endif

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

I8B unpack_i8_fragment_simd8(uvec4 packed) {
    // ANV SIMD8 assigns one output column to each lane and K to components.
    // The lower and upper nibbles from each word become adjacent K values.
    I8B b;
    [[unroll]] for (uint word = 0u; word < 4u; ++word) {
        uint low = fp4_codes_i8(packed[word]);
        uint high = fp4_codes_i8(packed[word] >> 16u);
        [[unroll]] for (uint byte_pos = 0u; byte_pos < 4u; ++byte_pos) {
            b[word * 8u + byte_pos] = int8_t(low >> (byte_pos * 8u));
            b[word * 8u + byte_pos + 4u] = int8_t(high >> (byte_pos * 8u));
        }
    }
    return b;
}

float nvfp4_i8_weight_scale(uint exponents, uint group) {
    return nvfp4_scale((exponents >> (group * 8u)) & 255u) * 0.5;
}

void i8_accumulate_anv_simd8(inout float sum[8], I32C product,
                             float a_scale[8], float b_scale[8]) {
    // SIMD8 lane is the output column; accumulator component is the output row.
    [[unroll]] for (uint row = 0u; row < 8u; ++row)
        sum[row] = fma(float(product[row]), a_scale[row] * b_scale[row], sum[row]);
}
