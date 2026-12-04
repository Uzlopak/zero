#include "model_head_capture.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <fstream>
namespace zero {
namespace {
constexpr uint32_t magic=0x31444851;
static_assert(sizeof(float)==4 && std::endian::native==std::endian::little);
bool shape(size_t k,size_t n) {return k && k<=65536 && n && n<=1048576;}
Status validate(const ModelHeadCapture& c) {
  if (!shape(c.input.size(),c.logits.size()) || !c.weight_identity ||
      !std::ranges::all_of(c.input,[](float x){return std::isfinite(x);}) ||
      !std::ranges::all_of(c.logits,[](float x){return std::isfinite(x);}))
    return failure("invalid head capture shape, identity or finite values",ErrorCode::validation);
  return {};
}
}
Status write_head_capture(const std::string& path,const ModelHeadCapture& c) {
  ZERO_CHECK(validate(c));
  const std::array<uint32_t,8> header{magic,1,uint32_t(c.input.size()),uint32_t(c.logits.size()),
      c.context_begin,c.token,uint32_t(c.weight_identity),uint32_t(c.weight_identity>>32)};
  std::ofstream out(path,std::ios::binary|std::ios::noreplace);
  if (!out) return failure("cannot create new head capture: "+path,ErrorCode::io);
  out.write(reinterpret_cast<const char*>(header.data()),sizeof(header));
  for (const auto* row:{&c.input,&c.logits})
    out.write(reinterpret_cast<const char*>(row->data()),std::streamsize(row->size()*sizeof(float)));
  out.close();
  if (!out) return failure("writing head capture failed: "+path,ErrorCode::io);
  return {};
}
Result<ModelHeadCapture> read_head_capture(const std::string& path) {
  std::ifstream in(path,std::ios::binary);
  std::array<uint32_t,8> header{};
  if (!in.read(reinterpret_cast<char*>(header.data()),sizeof(header)))
    return failure("missing or truncated head capture: "+path,ErrorCode::io);
  if (header[0]!=magic || header[1]!=1 || !shape(header[2],header[3]))
    return failure("invalid head capture header: "+path,ErrorCode::validation);
  ModelHeadCapture c{header[4],header[5],header[6]|(uint64_t(header[7])<<32),
      std::vector<float>(header[2]),std::vector<float>(header[3])};
  for (auto* row:{&c.input,&c.logits})
    if (!in.read(reinterpret_cast<char*>(row->data()),std::streamsize(row->size()*sizeof(float))))
      return failure("truncated head capture values: "+path,ErrorCode::io);
  if (in.peek()!=std::char_traits<char>::eof() || in.bad())
    return failure("trailing bytes or read error in head capture: "+path,ErrorCode::validation);
  ZERO_CHECK(validate(c));
  return c;
}
}
