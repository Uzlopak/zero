#include "reference/qwen-image/vision.hpp"
#include "reference/qwen-image/ops.hpp"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <string>

namespace zero::qwen_image {
namespace {
constexpr uint32_t hidden=1152, heads=16, head_dim=72, blocks=27, patch=16, table_side=48;
struct Place { uint32_t y{}, x{}; };

struct File {
  std::span<const GgufTensor> tensors;
  std::span<const uint8_t> bytes;
  // A matrix with `columns` inputs, whatever its GGUF shape.
  Result<Matrix> matrix(const std::string& name, uint32_t columns) const {
    const auto it=std::ranges::find(tensors,name,&GgufTensor::name);
    if (it==tensors.end()) return failure("vision tower: "+name+" is missing",ErrorCode::validation);
    uint64_t values=1;
    for (const uint64_t side:it->shape) values*=side;
    if (values%columns || it->byte_offset>bytes.size() || it->byte_size>bytes.size()-it->byte_offset)
      return failure("vision tower: "+name+" has another shape",ErrorCode::validation);
    return Matrix{it->type,bytes.subspan(it->byte_offset,it->byte_size),static_cast<uint32_t>(values/columns),columns};
  }
  Result<std::vector<float>> vector(const std::string& name, uint32_t size) const {
    ZERO_ASSIGN(m,matrix(name,size));
    return decode_vector(m);
  }
  Result<std::vector<float>> project(const std::string& name, uint32_t columns, std::span<const float> x) const {
    ZERO_ASSIGN(weight,matrix(name+".weight",columns));
    ZERO_ASSIGN(bias,vector(name+".bias",weight.rows));
    ZERO_ASSIGN(y,linear(weight,x));
    for (size_t i=0;i<y.size();++i) y[i]+=bias[i%bias.size()];
    return y;
  }
  Status norm(const std::string& name, uint32_t width, std::vector<float>& x) const {
    ZERO_ASSIGN(scale,vector(name+".weight",width));
    ZERO_ASSIGN(bias,vector(name+".bias",width));
    layer_norm_rows(x,width,1e-6f);
    for (size_t i=0;i<x.size();++i) x[i]=x[i]*scale[i%width]+bias[i%width];
    return {};
  }
};

// The learned 48x48 table, stretched over the patches corner to corner.
void add_positions(std::span<const float> table, std::span<const Place> places, uint32_t rows, uint32_t columns,
                   std::vector<float>& x) {
  for (size_t t=0;t<places.size();++t) {
    const float y=float(places[t].y)*47.0f/float(rows-1), column=float(places[t].x)*47.0f/float(columns-1);
    const uint32_t y0=std::min(uint32_t(y),47u), x0=std::min(uint32_t(column),47u);
    const uint32_t y1=std::min(y0+1,47u), x1=std::min(x0+1,47u);
    const float fy=y-float(y0), fx=column-float(x0);
    for (size_t c=0;c<hidden;++c) {
      const auto at=[&](uint32_t row, uint32_t col) { return table[(size_t(row)*table_side+col)*hidden+c]; };
      x[t*hidden+c]+=(1-fy)*((1-fx)*at(y0,x0)+fx*at(y0,x1))+fy*((1-fx)*at(y1,x0)+fx*at(y1,x1));
    }
  }
}

// Pairs 0-17 of a head turn with the row, 18-35 with the column; a pair is values p and p + 36.
void rotate(std::span<float> x, std::span<const Place> places) {
  for (size_t t=0;t<places.size();++t)
    for (size_t head=0;head<heads;++head) {
      const auto v=x.subspan((t*heads+head)*head_dim,head_dim);
      for (uint32_t p=0;p<head_dim/2;++p) {
        const float angle=float(p<18?places[t].y:places[t].x)*std::pow(10000.0f,-float(p%18)/18.0f);
        const float cosine=std::cos(angle), sine=std::sin(angle), a=v[p], b=v[p+36];
        v[p]=a*cosine-b*sine;
        v[p+36]=a*sine+b*cosine;
      }
    }
}

Status block_pass(const File& file, const std::string& base, std::span<const Place> places, std::vector<float>& x) {
  std::vector<float> h=x;
  ZERO_CHECK(file.norm(base+"ln1",hidden,h));
  ZERO_ASSIGN(qkv,file.project(base+"attn_qkv",hidden,h));
  std::vector<float> q, k, v;
  for (size_t t=0;t<places.size();++t) {
    const auto row=std::span(qkv).subspan(t*3*hidden,3*hidden);
    q.insert(q.end(),row.begin(),row.begin()+hidden);
    k.insert(k.end(),row.begin()+hidden,row.begin()+2*hidden);
    v.insert(v.end(),row.begin()+2*hidden,row.end());
  }
  rotate(q,places);
  rotate(k,places);
  ZERO_ASSIGN(attended,attention(q,k,v,hidden,head_dim,false));
  ZERO_ASSIGN(out,file.project(base+"attn_out",hidden,attended));
  for (size_t i=0;i<x.size();++i) x[i]+=out[i];
  h=x;
  ZERO_CHECK(file.norm(base+"ln2",hidden,h));
  ZERO_ASSIGN(up,file.project(base+"ffn_up",hidden,h));
  for (float& a:up) a=0.5f*a*(1.0f+std::tanh(0.79788456080286535588f*a*(1.0f+0.044715f*a*a)));
  ZERO_ASSIGN(down,file.project(base+"ffn_down",4304,up));
  for (size_t i=0;i<x.size();++i) x[i]+=down[i];
  return {};
}

// Four patches side by side are one row of 4,608. The last block normalizes each patch, DeepStack the whole row.
Result<std::vector<float>> merge(const File& file, std::vector<float> x, const std::string& norm, uint32_t norm_width,
                                 const std::string& up, const std::string& down) {
  ZERO_CHECK(file.norm(norm,norm_width,x));
  ZERO_ASSIGN(inner,file.project(up,4*hidden,x));
  for (float& a:inner) a=0.5f*a*std::erfc(-a/std::numbers::sqrt2_v<float>);
  return file.project(down,4*hidden,inner);
}
}

Result<VisionRows> encode_vision(std::span<const GgufTensor> tensors, std::span<const uint8_t> bytes,
    std::span<const uint32_t> deep_blocks, std::span<const uint8_t> rgb, uint32_t height, uint32_t width,
    bool half_pixels) {
  if (!height || !width || height%32 || width%32 || rgb.size()!=size_t(height)*width*3)
    return failure("vision tower: the picture's sides must be multiples of 32");
  const File file{tensors,bytes};
  const uint32_t rows=height/patch, columns=width/patch;
  // Patches in groups of 2x2.
  std::vector<Place> places;
  for (uint32_t y=0;y<rows;y+=2)
    for (uint32_t x=0;x<columns;x+=2)
      for (uint32_t i=0;i<4;++i) places.push_back({y+i/2,x+i%2});
  std::vector<float> pixels;
  for (const Place& p:places)
    for (uint32_t c=0;c<3;++c)
      for (uint32_t y=0;y<patch;++y)
        for (uint32_t x=0;x<patch;++x)
          pixels.push_back(float(rgb[((size_t(p.y)*patch+y)*width+size_t(p.x)*patch+x)*3+c])/127.5f-1.0f);
  if (half_pixels) for (float& p:pixels) p=float(_Float16(p));
  // A still picture is two equal frames, each with its own weights.
  std::vector<float> x;
  for (const char* name:{"v.patch_embd.weight","v.patch_embd.weight.1"}) {
    ZERO_ASSIGN(weight,file.matrix(name,3*patch*patch));
    ZERO_ASSIGN(part,linear(weight,pixels));
    x.resize(part.size());
    for (size_t i=0;i<x.size();++i) x[i]+=part[i];
  }
  ZERO_ASSIGN(bias,file.vector("v.patch_embd.bias",hidden));
  for (size_t i=0;i<x.size();++i) x[i]+=bias[i%hidden];
  ZERO_ASSIGN(table,file.vector("v.position_embd.weight",table_side*table_side*hidden));
  add_positions(table,places,rows,columns,x);
  VisionRows out;
  for (uint32_t i=0;i<blocks;++i) {
    ZERO_CHECK(block_pass(file,"v.blk."+std::to_string(i)+'.',places,x));
    if (std::ranges::find(deep_blocks,i)==deep_blocks.end()) continue;
    const std::string base="v.deepstack."+std::to_string(i);
    ZERO_ASSIGN(merged,merge(file,x,base+".norm",4*hidden,base+".fc1",base+".fc2"));
    out.deep.push_back(std::move(merged));
  }
  ZERO_ASSIGN(merged,merge(file,std::move(x),"v.post_ln",hidden,"mm.0","mm.2"));
  out.rows=std::move(merged);
  return out;
}
}
