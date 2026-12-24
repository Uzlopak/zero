#include "format/npy.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cstring>
#include <fstream>
#include <iterator>
#include <string_view>

namespace zero {
namespace {
// The text after 'key': in the header dictionary.
[[nodiscard]] Result<std::string_view> entry(std::string_view header, std::string_view key) {
  const size_t at=header.find(key);
  if (at==std::string_view::npos) return failure("npy: missing header key "+std::string(key),ErrorCode::validation);
  std::string_view rest=header.substr(at+key.size());
  while (!rest.empty() && (rest.front()==':' || rest.front()==' ' || rest.front()=='\'')) rest.remove_prefix(1);
  return rest;
}
}

Result<NpyArray> parse_npy(std::span<const uint8_t> file) {
  constexpr std::array<uint8_t,6> magic{0x93,'N','U','M','P','Y'};
  if (file.size()<10 || !std::equal(magic.begin(),magic.end(),file.begin()) || file[6]<1 || file[6]>3)
    return failure("npy: not a NumPy array",ErrorCode::validation);
  const size_t length_bytes=file[6]==1?2:4, start=8+length_bytes;
  if (file.size()<start) return failure("npy: truncated header",ErrorCode::validation);
  size_t length=0;
  for (size_t i=0;i<length_bytes;++i) length|=size_t(file[8+i])<<(8*i);
  if (length>file.size()-start) return failure("npy: truncated header",ErrorCode::validation);
  const std::string_view header(reinterpret_cast<const char*>(file.data())+start,length);
  ZERO_ASSIGN(order,entry(header,"'fortran_order'"));
  if (!order.starts_with("False")) return failure("npy: Fortran order is unsupported",ErrorCode::unsupported);
  ZERO_ASSIGN(descr,entry(header,"'descr'"));
  const std::string_view type=descr.substr(0,std::min<size_t>(descr.find('\''),descr.size()));
  const size_t width=type=="|u1"?1:type=="<i4"||type=="<f4"?4:type=="<i8"?8:0;
  if (!width) return failure("npy: unsupported dtype "+std::string(type),ErrorCode::unsupported);
  ZERO_ASSIGN(dims,entry(header,"'shape'"));
  const size_t close=dims.find(')');
  if (!dims.starts_with("(") || close==std::string_view::npos) return failure("npy: bad shape",ErrorCode::validation);
  NpyArray array;
  const std::span<const uint8_t> data=file.subspan(start+length);
  uint64_t count=1;
  for (std::string_view rest=dims.substr(1,close-1);!rest.empty();) {
    if (rest.front()==',' || rest.front()==' ') { rest.remove_prefix(1); continue; }
    const size_t end=std::min(rest.find(','),rest.size());
    ZERO_ASSIGN(dimension,parse_number<uint64_t>(rest.substr(0,end),"npy dimension"));
    if (dimension && count>data.size()/dimension) return failure("npy: shape exceeds the data",ErrorCode::validation);
    count*=dimension;
    array.shape.push_back(dimension);
    rest.remove_prefix(end);
  }
  if (data.size()!=count*width) return failure("npy: data size differs from the shape",ErrorCode::validation);
  array.values.resize(count);
  for (size_t i=0;i<count;++i) {
    const uint8_t* from=data.data()+i*width;
    if (type=="<f4") std::memcpy(&array.values[i],from,4);
    else {
      int64_t value=0;
      if (width==1) value=*from;
      else if (width==4) { int32_t narrow=0; std::memcpy(&narrow,from,4); value=narrow; }
      else std::memcpy(&value,from,8);
      if (value>(1<<24) || value<-(1<<24)) return failure("npy: integer too large",ErrorCode::unsupported);
      array.values[i]=static_cast<float>(value);
    }
  }
  return array;
}

Result<NpyArray> read_npy(const std::string& path) {
  std::ifstream file(path,std::ios::binary);
  if (!file) return failure("npy: cannot open "+path,ErrorCode::io);
  const std::vector<uint8_t> bytes{std::istreambuf_iterator<char>(file),std::istreambuf_iterator<char>()};
  if (file.bad()) return failure("npy: cannot read "+path,ErrorCode::io);
  return parse_npy(bytes);
}
}
