// The draft block's forward pass of Dflash2Reference: five sublayer pairs, each attention and SwiGLU wrapped in
// the two-sided dynamic convolution, then the final norm.
#include "reference/dflash2/conv.hpp"
#include "reference/dflash2/reference.hpp"
#include "reference/dflash2/reference_ops.hpp"

#include <cmath>

namespace zero {
namespace {
std::unexpected<Error> invalid(const std::string& detail) {
  return failure("DFlash 2 reference: "+detail,ErrorCode::validation);
}
using Rows=std::vector<std::vector<float>>;

std::vector<float> flatten(const Rows& rows) {
  std::vector<float> out;
  for (const auto& row:rows) out.insert(out.end(),row.begin(),row.end());
  return out;
}
Rows split(const std::vector<float>& flat, size_t rows) {
  Rows out(rows);
  const size_t width=rows?flat.size()/rows:0;
  for (size_t r=0;r<rows;++r) out[r].assign(flat.begin()+ptrdiff_t(r*width),flat.begin()+ptrdiff_t((r+1)*width));
  return out;
}
}

Result<std::vector<float>> Dflash2Reference::forward(std::span<const float> embeddings, uint32_t rows, uint32_t pos) const {
  const auto& c=w_.config;
  const size_t h=c.hidden, qd=size_t(c.heads)*c.head_dim, kvd=size_t(c.kv_heads)*c.head_dim;
  const size_t projected=size_t(2)*c.conv_kernel*(h/c.conv_group), per_kv=c.heads/c.kv_heads;
  if (!rows || rows>c.block) return invalid("a block has 1 to "+std::to_string(c.block)+" rows");
  if (pos>held_) return invalid("the block starts past the context held");
  if (embeddings.size()!=size_t(rows)*h) return invalid("embeddings have the wrong size");
  Rows x=split(std::vector<float>(embeddings.begin(),embeddings.end()),rows);
  const auto convolve=[&](const Rows& in, const Rows& dynamic, const std::vector<float>& base, uint32_t side) -> Result<Rows> {
    ZERO_ASSIGN(out,dflash2_conv(flatten(in),flatten(dynamic),base,rows,uint32_t(h),c.conv_kernel,c.conv_group,side));
    return split(out,rows);
  };
  for (uint32_t l=0;l<c.layers;++l) {
    const auto& layer=w_.layers[l];
    Rows normed=x, dynamic(rows);
    for (uint32_t r=0;r<rows;++r) {
      rms_norm(normed[r],layer.input_norm,c.epsilon);
      dynamic[r]=matvec(layer.attention_projection,projected,h,normed[r]);
    }
    ZERO_ASSIGN(prepared,convolve(normed,dynamic,layer.attention_base,0));
    Rows q(rows), k(rows), v(rows), attended(rows);
    for (uint32_t r=0;r<rows;++r) {
      q[r]=matvec(layer.q,qd,h,prepared[r]);
      k[r]=matvec(layer.k,kvd,h,prepared[r]);
      v[r]=matvec(layer.v,kvd,h,prepared[r]);
      prepare_heads(q[r],c.heads,c.head_dim,layer.q_norm,c.epsilon,pos+r,c.rope_theta);
      prepare_heads(k[r],c.kv_heads,c.head_dim,layer.k_norm,c.epsilon,pos+r,c.rope_theta);
    }
    for (uint32_t r=0;r<rows;++r) {
      const uint32_t position=pos+r, first=position+1>c.window?position+1-c.window:0;
      attended[r].assign(qd,0.f);
      for (uint32_t head=0;head<c.heads;++head) {
        const size_t offset=size_t(head/per_kv)*c.head_dim;
        std::vector<float> scores;
        std::vector<const float*> values;
        const auto visible=[&](uint32_t key_position, const float* key, const float* value) {
          if (key_position<first) return;
          double dot=0;
          for (uint32_t d=0;d<c.head_dim;++d) dot+=double(q[r][size_t(head)*c.head_dim+d])*key[offset+d];
          scores.push_back(float(dot/std::sqrt(double(c.head_dim))));
          values.push_back(value+offset);
        };
        for (uint32_t p=0;p<pos;++p) visible(p,&keys_[l][size_t(p)*kvd],&values_[l][size_t(p)*kvd]);
        for (uint32_t m=0;m<rows;++m) if (!c.causal || m<=r) visible(pos+m,k[m].data(),v[m].data());
        softmax(scores);
        for (size_t i=0;i<scores.size();++i)
          for (uint32_t d=0;d<c.head_dim;++d) attended[r][size_t(head)*c.head_dim+d]+=scores[i]*values[i][d];
      }
    }
    Rows projected_rows(rows);
    for (uint32_t r=0;r<rows;++r) projected_rows[r]=matvec(layer.o,h,qd,attended[r]);
    ZERO_ASSIGN(attention,convolve(projected_rows,dynamic,layer.attention_base,1));
    Rows residual=x, ffn_in(rows), ffn_dynamic(rows), act(rows);
    for (uint32_t r=0;r<rows;++r) {
      for (size_t i=0;i<h;++i) residual[r][i]+=attention[r][i];
      ffn_in[r]=residual[r];
      rms_norm(ffn_in[r],layer.post_norm,c.epsilon);
      ffn_dynamic[r]=matvec(layer.mlp_projection,projected,h,ffn_in[r]);
    }
    ZERO_ASSIGN(ffn_prepared,convolve(ffn_in,ffn_dynamic,layer.mlp_base,0));
    for (uint32_t r=0;r<rows;++r) {
      auto gate=matvec(layer.gate,c.ff,h,ffn_prepared[r]);
      const auto up=matvec(layer.up,c.ff,h,ffn_prepared[r]);
      for (size_t i=0;i<c.ff;++i) gate[i]=silu(gate[i])*up[i];
      act[r]=matvec(layer.down,h,c.ff,gate);
    }
    ZERO_ASSIGN(ffn,convolve(act,ffn_dynamic,layer.mlp_base,1));
    for (uint32_t r=0;r<rows;++r)
      for (size_t i=0;i<h;++i) x[r][i]=residual[r][i]+ffn[r][i];
  }
  for (auto& row:x) rms_norm(row,w_.norm,c.epsilon);
  return flatten(x);
}
}
