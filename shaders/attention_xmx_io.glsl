// Same split-Q8 and auxiliary word-offset ABI as fused_attention_proj.comp.
layout(constant_id=SPEC_ID_BATCH_M) const uint M=64u;
layout(constant_id=SPEC_ID_HIDDEN_DIM) const uint K=2304u;
layout(constant_id=SPEC_ID_MOE_INTERMEDIATE_DIM) const uint Q_ROWS=3072u;
layout(constant_id=SPEC_ID_NUM_EXPERTS) const uint KV_ROWS=1024u;
layout(constant_id=SPEC_ID_WEIGHT_FORMAT) const uint FORMAT=0u;
layout(std430,binding=0) readonly buffer XQ { vec4 xq[]; };
layout(std430,binding=1) readonly buffer XK { vec4 xk[]; };
layout(std430,binding=2) readonly buffer XV { vec4 xv[]; };
layout(std430,binding=3) readonly buffer QKV { uint qkv_words[]; };
layout(std430,binding=4) readonly buffer QKVScales { uint qkv_scales[]; };
layout(std430,binding=5) readonly buffer Aux { uint aux_words[]; };
layout(std430,binding=6) readonly buffer AuxScales { uint aux_scales[]; };
layout(std430,binding=7) writeonly buffer OutQ { float yq[]; };
layout(std430,binding=8) writeonly buffer OutK { float yk[]; };
layout(std430,binding=9) writeonly buffer OutV { float yv[]; };
layout(std430,binding=10) readonly buffer Step { uvec4 step; };
layout(std430,binding=11) writeonly buffer Gate { float yg[]; };
layout(std430,binding=12) writeonly buffer Sink { float ys[]; };
layout(std430,binding=13) writeonly buffer Relative { float yr[]; };
layout(std430,binding=14) readonly buffer Metadata { uint meta[]; };
layout(std430,binding=15) readonly buffer Packed { uint input_words[]; };
layout(std430,binding=15) readonly buffer HalfInputs { float16_t input_halves[]; };
const uint TOKENS=M==8u?8u:INKLING_ATTENTION_XMX_TOKENS;
uint matrix_rows(uint role) { return role==0u?Q_ROWS:role<3u?KV_ROWS:meta[role*8u]; }
uint weight_row_base(uint role) { return role==1u?Q_ROWS:role==2u?Q_ROWS+KV_ROWS:0u; }
uint stream_id(uint role) { return role==1u?1u:role==2u?2u:0u; }
vec4 activation(uint role,uint index) { return role==1u?xk[index]:role==2u?xv[index]:xq[index]; }
uint word(uint role,uint index) { return role<3u?qkv_words[index]:aux_words[meta[role*8u+2u]+index]; }
uint scale_word(uint role,uint index) { return role<3u?qkv_scales[index]:aux_scales[meta[role*8u+3u]+index]; }
void store_value(uint role,uint token,uint row,float value) {
    uint index=token*matrix_rows(role)+row;
    if (role==0u) yq[index]=value;
    else if (role==1u) yk[index]=value;
    else if (role==2u) yv[index]=value;
    else if (role==3u) yg[index]=value;
    else if (role==4u) ys[index]=value;
    else yr[index]=value;
}
vec2 decode_pair(uint bits,uint type) {
    return type==1u?unpackHalf2x16(bits):uintBitsToFloat(uvec2(bits<<16u,bits&0xffff0000u));
}
vec4 float_quad(uint role,uint type,uint index) {
    if (type==0u) return uintBitsToFloat(uvec4(word(role,index*4u),word(role,index*4u+1u),
        word(role,index*4u+2u),word(role,index*4u+3u)));
    return vec4(decode_pair(word(role,index*2u),type),decode_pair(word(role,index*2u+1u),type));
}
void project_dense(uint role,uint type,uint group,uint token) {
    uint row=group*8u+gl_SubgroupID;
    if (row>=matrix_rows(role) || token>=min(M,step.y)) return;
    float sum=0.0;
    [[dont_unroll]] for (uint c=gl_SubgroupInvocationID;c<K/4u;c+=8u)
        sum+=dot(activation(role,token*(K/4u)+c),float_quad(role,type,(weight_row_base(role)+row)*(K/4u)+c));
    sum=subgroupAdd(sum);
    if (gl_SubgroupInvocationID==0u) store_value(role,token,row,sum);
}
