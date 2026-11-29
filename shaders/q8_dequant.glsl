#ifndef ZERO_Q8_DEQUANT_GLSL
#define ZERO_Q8_DEQUANT_GLSL

int q8_word_value(uint packed, uint index) {
    return bitfieldExtract(int(packed), int(index * 8u), 8);
}

float q8_dot_word(uint packed, vec4 x) {
    vec4 q = vec4(q8_word_value(packed, 0u), q8_word_value(packed, 1u),
                  q8_word_value(packed, 2u), q8_word_value(packed, 3u));
    return dot(q, x);
}

float q8_dot_panel(uvec4 q, vec4 x0, vec4 x1, vec4 x2, vec4 x3) {
    float sum = q8_dot_word(q.x, x0);
    sum += q8_dot_word(q.y, x1);
    sum += q8_dot_word(q.z, x2);
    return sum + q8_dot_word(q.w, x3);
}

// The caller loads packed scales at block / 2 using the flat block index.
float q8_block_scale(uint packed, uint block) {
    return unpackHalf2x16(packed >> ((block & 1u) * 16u)).x;
}

#endif
