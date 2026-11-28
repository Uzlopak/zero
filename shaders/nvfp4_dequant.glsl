const float NVFP4_E2M1_LUT[16] = float[16](
    0.0, 0.5, 1.0, 1.5, 2.0, 3.0, 4.0, 6.0,
    -0.0, -0.5, -1.0, -1.5, -2.0, -3.0, -4.0, -6.0);

float nvfp4_scale(uint exponent) {
    return exp2(float(int(exponent) - 127));
}

uint nvfp4_nibble(uint packed, uint high_nibble) {
    return high_nibble == 0u ? packed & 0x0fu : (packed >> 4u) & 0x0fu;
}

float nvfp4_value(uint packed, uint exponent, uint high_nibble) {
    return nvfp4_scale(exponent) * NVFP4_E2M1_LUT[nvfp4_nibble(packed, high_nibble)];
}

// One lane decodes one FP4 byte pair. qbyte is in 0..7 for a 16-weight group;
// the low/high nibble then maps to the two adjacent weights in that byte.
void nvfp4_decode_pair(uint packed, uint exponent, uint qbyte,
                       out float value0, out float value1) {
    const uint byte = (packed >> ((qbyte & 3u) * 8u)) & 0xffu;
    value0 = nvfp4_value(byte, exponent, 0u);
    value1 = nvfp4_value(byte, exponent, 1u);
}
