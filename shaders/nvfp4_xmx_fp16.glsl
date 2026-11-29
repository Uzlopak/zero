f16vec4 unpack_fp4_word(uint word) {
    // For this lane, bytes 0 and 2 each encode two adjacent K values.
    // Distribute the four nibbles to byte lanes. The largest intermediate
    // in each byte is 224, so integer carries never cross byte boundaries.
    uint codes = (word & 0x000f000fu) | ((word & 0x00f000f0u) << 4u);
    uint magnitude = codes & 0x07070707u;
    uint nonzero = (magnitude + 0x07070707u) & 0x08080808u;
    uint normal = (magnitude + 0x06060606u) & 0x08080808u;
    uint biased = magnitude + ((nonzero * 27u + normal) >> 3u);
    // The eight low bits of each binary16 encoding are zero.
    uint high = (biased << 1u) | ((codes & 0x08080808u) << 4u);
    uint low_pair = ((high << 8u) & 0x0000ff00u) | ((high << 16u) & 0xff000000u);
    uint high_pair = ((high >> 8u) & 0x0000ff00u) | (high & 0xff000000u);
    return f16vec4(unpackFloat2x16(low_pair), unpackFloat2x16(high_pair));
}
