#include "format/npy.hpp"
#include "core/file_read.hpp"
#include <algorithm>
#include <array>
#include <cstring>
#include <string_view>

namespace zero {
namespace {
// The text after 'key': in the header dictionary. A search for the name, which NumPy's own headers allow: this is not
// a parser of Python literals.
[[nodiscard]] Result<std::string_view> entry(std::string_view header, std::string_view key) {
  const size_t at=header.find(key);
  if (at==std::string_view::npos) return failure("npy: missing header key "+std::string(key),ErrorCode::validation);
  std::string_view rest=header.substr(at+key.size());
  while (!rest.empty() && (rest.front()==':' || rest.front()==' ' || rest.front()=='\'')) rest.remove_prefix(1);
  return rest;
}

// The dimensions of "(2, 3)".
[[nodiscard]] Result<std::vector<uint64_t>> dimensions(std::string_view text) {
  const size_t close=text.find(')');
  if (!text.starts_with("(") || close==std::string_view::npos) return failure("npy: bad shape",ErrorCode::validation);
  std::vector<uint64_t> shape;
  for (std::string_view rest=text.substr(1,close-1);!rest.empty();) {
    if (rest.front()==',' || rest.front()==' ') { rest.remove_prefix(1); continue; }
    const size_t end=std::min(rest.find(','),rest.size());
    ZERO_ASSIGN(dimension,parse_number<uint64_t>(rest.substr(0,end),"npy dimension"));
    shape.push_back(dimension);
    rest.remove_prefix(end);
  }
  return shape;
}

// `count` integers of `width` bytes (1, unsigned; 4 or 8, signed) as floats that hold them exactly.
[[nodiscard]] Status convert_integers(const uint8_t* data, size_t width, std::span<float> out) {
  for (size_t i=0;i<out.size();++i) {
    const uint8_t* from=data+i*width;
    int64_t value=0;
    if (width==1) value=*from;
    else if (width==4) { int32_t narrow=0; std::memcpy(&narrow,from,4); value=narrow; }
    else std::memcpy(&value,from,8);
    if (value>(1<<24) || value<-(1<<24)) return failure("npy: integer too large",ErrorCode::unsupported);
    out[i]=static_cast<float>(value);
  }
  return {};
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
  const bool real=type=="<f4";
  const size_t width=type=="|u1"?1:type=="<i4"||real?4:type=="<i8"?8:0;
  if (!width) return failure("npy: unsupported dtype "+std::string(type),ErrorCode::unsupported);
  ZERO_ASSIGN(dims,entry(header,"'shape'"));
  NpyArray array;
  ZERO_ASSIGN(shape,dimensions(dims));
  array.shape=std::move(shape);
  const std::span<const uint8_t> data=file.subspan(start+length);
  // A zero dimension empties the array wherever it stands.
  uint64_t count=std::ranges::contains(array.shape,uint64_t(0)) ? 0 : 1;
  for (size_t i=0;count && i<array.shape.size();++i) {
    if (count>data.size()/array.shape[i]) return failure("npy: shape exceeds the data",ErrorCode::validation);
    count*=array.shape[i];
  }
  if (data.size()!=count*width) return failure("npy: data size differs from the shape",ErrorCode::validation);
  array.values.resize(count);
  if (!count) return array;
  if (real) std::memcpy(array.values.data(),data.data(),data.size());
  else ZERO_CHECK(convert_integers(data.data(),width,array.values));
  return array;
}

Result<NpyArray> read_npy(const std::string& path) {
  auto opened=open_regular_file(path);
  if (!opened) return failure("npy: "+opened.error().message,opened.error().code,opened.error().native_code);
  std::vector<uint8_t> bytes(opened->size);
  ZERO_CHECK(pread_exact(opened->fd.get(),0,bytes));
  return parse_npy(bytes);
}
}
