// Preserve the packer's explicit FP16 reconstruction: ANV may otherwise fold
// the FP32 -> FP16 -> FP32 round trip and destroy the residual components.
vec2 inkling_half_value(uint word) {
    uvec2 bits = uvec2(word & 0xffffu, word >> 16u);
    uvec2 exponent = (bits >> 10u) & 31u;
    uvec2 mantissa = bits & 1023u;
    uvec2 sign = (bits & 0x8000u) << 16u;
    vec2 value = uintBitsToFloat(((exponent + 112u) << 23u) | (mantissa << 13u));
    value = mix(value, vec2(mantissa) * 5.9604644775390625e-8, equal(exponent, uvec2(0u)));
    value = mix(value, uintBitsToFloat(0x7f800000u | (mantissa << 13u)), equal(exponent, uvec2(31u)));
    return uintBitsToFloat(floatBitsToUint(value) | sign);
}

uvec3 inkling_split_parts(vec2 value, out bool bad) {
    uint high = packHalf2x16(value);
    precise vec2 remainder = (value - inkling_half_value(high)) * 4096.0;
    uint middle = packHalf2x16(remainder);
    precise vec2 tail = (remainder - inkling_half_value(middle)) * 4096.0;
    uint low = packHalf2x16(tail);
    bad = any(notEqual(inkling_half_value(low), tail));
    return bad ? uvec3(0u) : uvec3(high,middle,low);
}

float inkling_half_scalar(uint bits) {
    uint exponent = (bits >> 10u) & 31u, mantissa = bits & 1023u;
    float value = uintBitsToFloat(((exponent+112u)<<23u) | (mantissa<<13u));
    if (exponent==0u) value = float(mantissa)*5.9604644775390625e-8;
    if (exponent==31u) value = uintBitsToFloat(0x7f800000u | (mantissa<<13u));
    return uintBitsToFloat(floatBitsToUint(value) | ((bits & 0x8000u)<<16u));
}

uvec3 inkling_split_scalar(float value, out bool bad) {
    uint high = packHalf2x16(vec2(value,0.0));
    precise float remainder = (value-inkling_half_scalar(high))*4096.0;
    uint middle = packHalf2x16(vec2(remainder,0.0));
    precise float tail = (remainder-inkling_half_scalar(middle))*4096.0;
    uint low = packHalf2x16(vec2(tail,0.0));
    bad = inkling_half_scalar(low)!=tail;
    return bad ? uvec3(0u) : uvec3(high,middle,low);
}
