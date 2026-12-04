#define MatA coopmat<float16_t,gl_ScopeSubgroup,8,16,gl_MatrixUseA>
#define MatB coopmat<float16_t,gl_ScopeSubgroup,16,8,gl_MatrixUseB>
#define Acc coopmat<float,gl_ScopeSubgroup,8,8,gl_MatrixUseAccumulator>
MatB weight_tile(uint role,uint row,uint panel,out float scale) {
    MatB b=MatB(float16_t(0.0)); scale=0.0;
    if (row>=matrix_rows(role)) return b;
    uint index=(weight_row_base(role)+row)*(K/16u)+panel,block=index/2u;
    scale=q8_block_scale(scale_word(role,block/2u),block);
    // SIMD8 B: lane is the output column, element i is K element i.
    // Integer Q8 coefficients are exact in FP16; retain K32 scales in FP32.
    uvec4 packed=uvec4(word(role,index*4u),word(role,index*4u+1u),word(role,index*4u+2u),word(role,index*4u+3u));
    [[unroll]] for (uint i=0u;i<16u;++i)
        b[i]=float16_t(bitfieldExtract(int(packed[i/4u]),int((i%4u)*8u),8));
    return b;
}
mat2x4 dot_tile(MatB b,uint stream,uint token,uint panel) {
    mat2x4 sum=mat2x4(0.0);
    [[unroll]] for (uint part=0u;part<3u;++part) {
        MatA a;
        uint base=6u*M+stream*3u*M*K+part*M*K+token*K+panel*16u;
        coopMatLoad(a,input_halves,base,K,gl_CooperativeMatrixLayoutRowMajor);
        Acc y=coopMatMulAdd(a,b,Acc(0.0));
        float scale=uintBitsToFloat((127u-12u*part)<<23u);
        [[unroll]] for (uint i=0u;i<8u;++i) sum[i/4u][i%4u]=fma(y[i],scale,sum[i/4u][i%4u]);
    }
    return sum;
}
void direct_rows(uint role,uint first,uint token,uint count) {
    uint lane=gl_SubgroupInvocationID;
    [[dont_unroll]] for (uint t=0u;t<count;++t) {
        if (K>128u && input_words[stream_id(role)*M+token+t]==0u) continue;
        [[dont_unroll]] for (uint column=0u;column<8u;++column) {
            uint row=first+column;
            if (row>=matrix_rows(role)) continue;
            float sum=0.0;
            [[dont_unroll]] for (uint p=lane;p<K/16u;p+=8u) {
                uint index=(weight_row_base(role)+row)*(K/16u)+p,block=index/2u;
                float partial=0.0;
                [[dont_unroll]] for (uint w=0u;w<4u;++w)
                    partial+=q8_dot_word(word(role,index*4u+w),activation(role,(token+t)*(K/4u)+p*4u+w));
                sum=fma(partial,q8_block_scale(scale_word(role,block/2u),block),sum);
            }
            sum=subgroupAdd(sum);
            if (lane==column) store_value(role,token+t,row,sum);
        }
    }
}
void project_xmx(uint role,uint group,uint token) {
    // Eight SIMD8 subgroups each own eight output columns. Two eight-token
    // accumulators reuse each decoded Q8 weight tile within the subgroup.
    uint first=group*INKLING_ATTENTION_XMX_ROWS+gl_SubgroupID*8u;
    if (first>=matrix_rows(role) || token>=min(M,step.y)) return;
    uint row=first+gl_SubgroupInvocationID;
    // Short reductions have too little K work to amortize the three-plane
    // cooperative tile. Use the same native SIMD8 scalar dot for all rows.
    if (K<=128u) {
        direct_rows(role,first,token,min(TOKENS,min(M,step.y)-token));
        return;
    }
    mat2x4 sums[TOKENS/8u];
    [[unroll]] for (uint s=0u;s<TOKENS/8u;++s) sums[s]=mat2x4(0.0);
    [[dont_unroll]] for (uint panel=0u;panel<K/16u;++panel) {
        float scale;
        MatB b=weight_tile(role,row,panel,scale);
        [[unroll]] for (uint s=0u;s<TOKENS/8u;++s)
            sums[s]+=dot_tile(b,stream_id(role),token+s*8u,panel)*scale;
    }
    uint count=min(TOKENS,min(M,step.y)-token);
    // Bound store-address lifetimes after the reduction, preserving each
    // token's FP32 operation order.
    [[dont_unroll]] for (uint t=0u;t<count;++t)
        if (row<matrix_rows(role) && input_words[stream_id(role)*M+token+t]==0u)
            store_value(role,token+t,row,sums[t/8u][(t%8u)/4u][t%4u]);
    // Invalid FP32 rows keep the original SIMD8 dot/reduction order inside
    // this projection dispatch. The packer zeroes their DPAS operands.
    direct_rows(role,first,token,count);
}
