// Rare nonrepresentable FP32 rows stay in their canonical expert job. Each
// SIMD8 lane carries two logical SIMD16 K8 accumulators. ANV reduces each
// contiguous half first, then adds the half sums; retain that FP32 order.
// The common XMX path never enters this loop or needs a fallback launch/list.
#include "q8_dequant.glsl"

#ifdef XMX_GATE
layout(std430, binding = 12) readonly buffer RawInput { vec4 raw_values[]; };
layout(std430, binding = 6) writeonly buffer DirectParts { uint16_t direct_parts[]; };
#else
layout(std430, binding = 6) readonly buffer PackedSituQuads { uvec2 packed_quads[]; };

vec2 unpack_handoff_pair(uint high, uint middle, uint low) {
    uvec2 h=uvec2(high&65535u,high>>16u), m=uvec2(middle&65535u,middle>>16u);
    uvec2 l=uvec2(low&65535u,low>>16u);
    vec2 head=unpackHalf2x16(high);
    precise vec2 residual=fma(unpackHalf2x16(low),vec2(1.0/4096.0),unpackHalf2x16(middle));
    precise vec2 value=fma(residual,vec2(1.0/4096.0),head);
    value=mix(value,head,equal((m|l)&32767u,uvec2(0u)));
    // The escaped pattern from split_handoff is disjoint from a normal split.
    bvec2 escaped=bvec2((h.x<32u && (m.x&0xe000u)==0x4000u),(h.y<32u && (m.y&0xe000u)==0x4000u));
    return mix(value,uintBitsToFloat((h<<27u)|((m&0x1fffu)<<14u)|l),escaped);
}

vec4 direct_handoff(uint quad) {
    const uint plane=PACKED_ROWS*(K/4u);
    uvec2 h=packed_quads[quad],m=packed_quads[quad+plane],l=packed_quads[quad+2u*plane];
    return vec4(unpack_handoff_pair(h.x,m.x,l.x),unpack_handoff_pair(h.y,m.y,l.y));
}
#endif

uint direct_word(uint index) { return weight_pairs[index/2u][index&1u]; }

vec4 direct_fp4(uint packed) {
    uvec4 n=(uvec4(packed)>>uvec4(0u,4u,8u,12u))&15u;
    vec4 m=vec4((uvec4(0xc8643210u)>>((n&7u)*4u))&15u);
    return mix(m,-m,greaterThanEqual(n,uvec4(8u)));
}

vec2 direct_panel(uint tile, uint column, uint panel, vec4 front, vec4 back) {
#ifdef INKLING_MOE_Q8
    uint block=(tile*(K/64u)+panel/8u)*INKLING_MOE_Q8_TILE_WORDS;
    uint word=block+8u+((panel&7u)/2u)*32u+column*4u+(panel&1u)*2u;
    float v=q8_dot_word(direct_word(word),front)+q8_dot_word(direct_word(word+1u),back);
    return vec2(v,q8_block_scale(direct_word(block+column),panel/4u));
#else
    uint block=(tile*(K/64u)+panel/8u)*72u, sub=panel&7u;
    uint offset=block+8u+(sub>>1u)*16u+column*2u, shift=(sub&1u)*16u;
    float v=dot(front,direct_fp4(direct_word(offset)>>shift))+
            dot(back,direct_fp4(direct_word(offset+1u)>>shift));
    uint encoded=(direct_word(block+column)>>(sub/2u*8u))&255u;
    uint exponent=(encoded>>3u)&15u, mantissa=encoded&7u;
    float scale=exponent==0u ? float(mantissa)*(1.0/1024.0)
        : uintBitsToFloat(((exponent+119u)<<23u)|(mantissa<<20u));
    return vec2(v,encoded==0x7fu ? 0.0 : scale);
#endif
}

void direct_rows(uint tile, uint job, uint base, uint count, uint expert, uint r_tile) {
    [[dont_unroll]] for (uint n=0u;n<count;++n) {
        uint slot=compact.jobs[base+2u+n], route=slot&65535u;
#ifdef XMX_GATE
        if (invalid[route]==0u) continue;
#else
        if (invalid[ROUTE_CAPACITY+route]==0u) continue;
#endif
        // Flags are uniform within a subgroup; every reduction is converged.
        [[dont_unroll]] for (uint c=0u;c<ROWS_PER_SUBGROUP;++c) {
            vec2 sum=vec2(0.0);
#ifdef XMX_GATE
            [[dont_unroll]] for (uint projection=0u;projection<2u;++projection) {
#else
            const uint projection=0u;
            {
#endif
            vec2 partial=vec2(0.0);
            [[dont_unroll]] for (uint panel=gl_SubgroupInvocationID;panel<K/8u;panel+=16u) {
            [[unroll]] for (uint half_lane=0u;half_lane<2u;++half_lane) {
                uint p=panel+half_lane*8u;
                if (p>=K/8u) continue;
#ifdef INKLING_MOE_Q8
                uint quad=2u*p, distance=1u;
#else
                uint quad=4u*(p/2u)+(p&1u), distance=2u;
#endif
#ifdef XMX_GATE
                quad+=(slot>>16u)*(K/4u);
                vec4 front=raw_values[quad], back=raw_values[quad+distance];
#else
                quad+=(job*8u+n)*(K/4u);
                vec4 front=direct_handoff(quad), back=direct_handoff(quad+distance);
#endif
                vec2 a=direct_panel(tile,c+projection*4u,p,front,back);
                partial[half_lane]=fma(a.x,a.y,partial[half_lane]);
            }
            }
            vec2 reduced=subgroupAdd(partial);
            sum[projection]=reduced.x+reduced.y;
            }
            if (gl_SubgroupInvocationID!=0u) continue;
            uint row=r_tile*ROWS_PER_SUBGROUP+c;
#ifdef XMX_GATE
            sum*=gate_scale[expert];
            float g=beta*tanh(sum.x/beta)*moe_sigmoid(sum.x);
            float u=linear_beta*tanh(sum.y/linear_beta);
            precise float value=g*u;
            bool bad;
            uvec3 bits=split_handoff(value,bad);
            uint id=(job*8u+n)*INTERMEDIATE+row;
            const uint plane=PACKED_ROWS*INTERMEDIATE;
            direct_parts[id]=uint16_t(bits.x);
            direct_parts[id+plane]=uint16_t(bits.y);
            direct_parts[id+2u*plane]=uint16_t(bits.z);
            if (bad) atomicExchange(invalid[ROUTE_CAPACITY+route],1u);
#else
            partials[route*HIDDEN+row]=(sum.x*down_scale[expert])*routes[route].weight;
#endif
        }
    }
}
