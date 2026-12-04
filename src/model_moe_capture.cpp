#include "model_moe_capture.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <fstream>

namespace zero {
namespace {
constexpr uint32_t magic=0x31584d5a;
static_assert(std::endian::native==std::endian::little && sizeof(float)==4 && sizeof(ModelMoeRoute)==8);
bool shape(uint32_t hidden,uint32_t experts,uint32_t top) {
  return hidden && hidden<=65536 && experts && experts<=65536 && top && top<=256 && top<=experts;
}
Status validate(const ModelMoeCapture& c) {
  if (!shape(uint32_t(c.input.size()),c.experts,uint32_t(c.routes.size())) ||
      c.input.size()>65536 || c.routes.size()>256 ||
      !std::ranges::all_of(c.input,[](float x){return std::isfinite(x);}))
    return failure("invalid MoE capture shape or activation values",ErrorCode::validation);
  for (size_t i=0;i<c.routes.size();++i) {
    if (c.routes[i].expert>=c.experts || !std::isfinite(c.routes[i].weight))
      return failure("invalid captured expert or route weight",ErrorCode::validation);
    for (size_t j=0;j<i;++j) if (c.routes[j].expert==c.routes[i].expert)
      return failure("duplicate captured expert",ErrorCode::validation);
  }
  return {};
}
}

Status write_moe_capture(const std::string& path,const ModelMoeCapture& c) {
  ZERO_CHECK(validate(c));
  const std::array<uint32_t,12> header{magic,1,uint32_t(c.input.size()),c.experts,uint32_t(c.routes.size()),
      c.context_begin,c.logical_layer,c.physical_layer,c.token,0,
      uint32_t(c.weight_identity),uint32_t(c.weight_identity>>32)};
  // Capture files are new artifacts: never truncate an existing model or report.
  std::ofstream out(path,std::ios::binary|std::ios::out|std::ios::noreplace);
  if (!out) return failure("cannot create MoE capture: "+path,ErrorCode::io);
  out.write(reinterpret_cast<const char*>(header.data()),sizeof(header));
  out.write(reinterpret_cast<const char*>(c.input.data()),std::streamsize(c.input.size()*sizeof(float)));
  out.write(reinterpret_cast<const char*>(c.routes.data()),std::streamsize(c.routes.size()*sizeof(ModelMoeRoute)));
  out.close();
  if (!out) return failure("cannot write MoE capture: "+path,ErrorCode::io);
  return {};
}

Result<ModelMoeCapture> read_moe_capture(const std::string& path) {
  std::ifstream in(path,std::ios::binary);
  if (!in) return failure("cannot open MoE capture: "+path,ErrorCode::io);
  std::array<uint32_t,12> h{};
  in.read(reinterpret_cast<char*>(h.data()),sizeof(h));
  if (!in || h[0]!=magic || h[1]!=1 || h[9]!=0 || !shape(h[2],h[3],h[4]))
    return failure("invalid MoE capture header",ErrorCode::validation);
  ModelMoeCapture c{h[3],h[5],h[6],h[7],h[8],std::vector<float>(h[2]),
      std::vector<ModelMoeRoute>(h[4]),uint64_t(h[10])|(uint64_t(h[11])<<32)};
  in.read(reinterpret_cast<char*>(c.input.data()),std::streamsize(c.input.size()*sizeof(float)));
  in.read(reinterpret_cast<char*>(c.routes.data()),std::streamsize(c.routes.size()*sizeof(ModelMoeRoute)));
  if (!in || in.peek()!=std::char_traits<char>::eof())
    return failure("truncated or trailing MoE capture data",ErrorCode::validation);
  ZERO_CHECK(validate(c));
  return c;
}
}
